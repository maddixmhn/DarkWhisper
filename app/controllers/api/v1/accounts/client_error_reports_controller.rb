# [whisker] Errors that the chat widget reported, for administrators
class Api::V1::Accounts::ClientErrorReportsController < Api::V1::Accounts::BaseController
  before_action :check_admin_authorization?

  def index
    render json: Current.account.client_error_reports.recent.page(params[:page] || 1).per(50)
  end

  def show
    render json: Current.account.client_error_reports.find(params[:id])
  end
end
