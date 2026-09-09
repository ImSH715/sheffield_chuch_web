class PrayerRequestsController < ApplicationController
  before_action :set_group

  def index
    @prayer_requests = @group.prayer_requests.latest.includes(:user, :written_for)
  end

  def new
    @prayer_request = @group.prayer_requests.build
  end

  def create
    @prayer_request = @group.prayer_requests.build
    @prayer_request.assign_attributes(prayer_params)
    @prayer_request.user = current_user
    @prayer_request.written_for = permitted_recipient

    if @prayer_request.save
      redirect_to group_prayer_requests_path(@group), notice: "기도제목이 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @prayer_request = @group.prayer_requests.find(params[:id])
    if current_user.admin? || current_user == @prayer_request.user || current_user == @prayer_request.written_for
      @prayer_request.destroy
      redirect_to group_prayer_requests_path(@group), notice: "기도제목이 삭제되었습니다."
    else
      redirect_to group_prayer_requests_path(@group), alert: "삭제 권한이 없습니다."
    end
  end

  private

  def set_group
    @group = Group.find(params[:group_id])
    unless current_user.admin? || current_user.group_id == @group.id
      redirect_to dashboard_path, alert: "접근 권한이 없습니다."
    end
  end

  def prayer_params
    params.require(:prayer_request).permit(:title, :body)
  end

  def permitted_recipient
    return current_user unless current_user.manager? || current_user.admin?

    @group.users.find_by(id: params.dig(:prayer_request, :written_for_id)) || current_user
  end
end
