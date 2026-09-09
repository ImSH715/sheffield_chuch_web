class GroupsController < ApplicationController
  def index
    if current_user.admin?
      @groups = Group.all
    elsif current_user.manager? && current_user.group
      @groups = Group.where(id: current_user.group_id)
    else
      @groups = Group.where(id: current_user.group_id)
    end
  end

  def show
    @group = Group.find(params[:id])
    authorize_group!
    @members = @group.users
    @group_notices = Notice.for_group(@group.id).latest.limit(5)
    @manager_notices = Notice.for_manager(@group.id).latest.limit(5) if current_user.manager? || current_user.admin?
    @prayer_requests = @group.prayer_requests.latest.limit(10)
  end

  private

  def authorize_group!
    return if current_user.admin?
    redirect_to dashboard_path, alert: "접근 권한이 없습니다." unless current_user.group_id == @group.id
  end
end
