class Api::V1::Accounts::WhiskerAi::ProvidersController < Api::V1::Accounts::BaseController
  before_action :current_account
  before_action :check_admin_authorization?
  before_action :fetch_provider, only: [:update, :destroy]

  def index
    render json: current_account.whisker_ai_providers.by_priority
  end

  def create
    @provider = current_account.whisker_ai_providers.build(provider_params)
    if @provider.save
      render json: @provider, status: :ok
    else
      render json: { errors: @provider.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    # An empty key field means: keep the stored key.
    if @provider.update(provider_params.reject { |name, value| name == 'api_key' && value.blank? })
      render json: @provider, status: :ok
    else
      render json: { errors: @provider.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @provider.destroy
    head :ok
  end

  def set_primary
    @provider = current_account.whisker_ai_providers.find(params[:id])
    ActiveRecord::Base.transaction do
      current_account.whisker_ai_providers.where(is_primary: true).where.not(id: @provider.id).find_each { |other| other.update!(is_primary: false) }
      @provider.update!(is_primary: true)
    end
    render json: @provider
  end

  private

  def fetch_provider
    @provider = current_account.whisker_ai_providers.find(params[:id])
  end

  def provider_params
    params.require(:provider).permit(:name, :base_url, :api_key, :is_primary, :fallback_order, :enabled, models: [])
  end
end
