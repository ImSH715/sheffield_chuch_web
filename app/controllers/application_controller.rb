class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :check_approved
  before_action :set_locale
  before_action :configure_permitted_parameters, if: :devise_controller?

  def after_sign_in_path_for(resource)
    dashboard_path
  end

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end

  private

  def set_locale
    I18n.locale = :ko
  end

  def check_approved
    return unless user_signed_in? && !current_user.approved?
    sign_out(current_user)
    redirect_to new_user_session_path, alert: "계정이 아직 승인되지 않았습니다. 관리자에게 문의하세요."
  end

  def require_admin!
    redirect_to dashboard_path, alert: "관리자 권한이 필요합니다." unless current_user.admin?
  end

  def require_manager!
    redirect_to dashboard_path, alert: "조장 이상의 권한이 필요합니다." unless current_user.manager?
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:last_name, :first_name])
    devise_parameter_sanitizer.permit(:account_update, keys: [:last_name, :first_name])
  end
end
