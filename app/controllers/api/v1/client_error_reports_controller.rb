# [whisker] Widgets run on other people's sites and report their errors here, without a login.
# Only the token of a real website inbox is accepted, and every field is cut to size.
class Api::V1::ClientErrorReportsController < ActionController::API
  LIMITS = { platform: 20, message: 1000, stack: 5000, url: 500 }.freeze

  def create
    report = params.require(:client_error_report).permit(:website_token, *LIMITS.keys)
    widget = Channel::WebWidget.find_by(website_token: report[:website_token]) if report[:website_token].present?
    return head :not_found unless widget

    fields = LIMITS.to_h { |name, size| [name, report[name].to_s.first(size)] }
    saved = ClientErrorReport.create(fields.merge(account: widget.account, website_token: widget.website_token,
                                                  user_agent: request.user_agent.to_s.first(500), app_version: DarkWhisper.version))
    head(saved.persisted? ? :ok : :unprocessable_entity)
  end
end
