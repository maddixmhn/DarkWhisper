# == Schema Information
#
# Table name: whisker_ai_providers
#
#  id             :bigint           not null, primary key
#  account_id     :bigint           not null
#  name           :string           not null
#  base_url       :string           not null
#  api_key        :string
#  models         :jsonb            not null, is an Array
#  is_primary     :boolean          default(FALSE)
#  fallback_order :integer          default(0)
#  monthly_cap    :decimal(10, 2)
#  enabled        :boolean          default(TRUE)
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  index_whisker_ai_providers_on_account_id  (account_id)
#  index_whisker_ai_providers_on_account_id_and_is_primary  (account_id,is_primary) UNIQUE WHERE (is_primary = true)
#

class WhiskerAi::Provider < ApplicationRecord
  self.table_name = 'whisker_ai_providers'

  encrypts :api_key, deterministic: true if Chatwoot.encryption_configured?

  belongs_to :account

  validates :name, presence: true
  validates :base_url, presence: true, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]) }
  validates :models, presence: true
  validate :at_most_one_primary_per_account, if: :is_primary?

  scope :enabled, -> { where(enabled: true) }
  scope :by_priority, -> { order(is_primary: :desc, fallback_order: :asc, id: :asc) }

  def api_base
    "#{base_url.chomp('/').delete_suffix('/v1')}/v1"
  end

  # The key goes in and never comes out again.
  def as_json(options = {})
    super({ except: [:api_key] }.merge(options || {})).merge('has_api_key' => api_key.present?)
  end

  private

  def at_most_one_primary_per_account
    existing = account.whisker_ai_providers.where(is_primary: true).where.not(id: id)
    errors.add(:is_primary, 'can only have one primary provider per account') if existing.exists?
  end
end
