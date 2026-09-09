class Admin::UsersController < Admin::BaseController
  def index
    @users = User.all.order(:created_at)
  end

  def show
    @user = User.find(params[:id])
  end

  def approve
    @user = User.find(params[:id])
    @user.update!(approved: true)
    redirect_to admin_users_path, notice: "#{@user.email} 님이 승인되었습니다."
  end

  def reject
    @user = User.find(params[:id])
    if @user == current_user
      redirect_to admin_users_path, alert: "현재 로그인한 관리자는 삭제할 수 없습니다."
      return
    end
    @user.destroy
    redirect_to admin_users_path, notice: "#{@user.email} 님이 해제(삭제)되었습니다."
  end

  def set_role
    @user = User.find(params[:id])
    if @user.update(user_role_params)
      redirect_to admin_users_path, notice: "역할이 변경되었습니다."
    else
      redirect_to admin_users_path, alert: "역할 변경에 실패했습니다."
    end
  end

  private

  def user_role_params
    params.require(:user).permit(:role, :group_id)
  end
end
