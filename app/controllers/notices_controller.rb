class NoticesController < ApplicationController
  before_action :require_manager!, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_notice, only: [:show, :edit, :update, :destroy]

  def index
    scope = Notice.latest
    if current_user.admin?
      @notices = scope
    elsif current_user.manager? && current_user.group
      @notices = scope.where(audience: [:church, :group, :manager_only])
                      .where("group_id IS NULL OR group_id = ?", current_user.group_id)
    elsif current_user.group
      @notices = scope.where(audience: [:church, :group])
                      .where("group_id IS NULL OR group_id = ?", current_user.group_id)
    else
      @notices = scope.for_church
    end
  end

  def show
  end

  def new
    @notice = current_user.notices.build
  end

  def create
    @notice = current_user.notices.build(manager_notice_params)
    if @notice.save
      redirect_to notices_path, notice: "공지사항이 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @notice.update(manager_notice_params)
      redirect_to notices_path, notice: "공지사항이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @notice.destroy
    redirect_to notices_path, notice: "공지사항이 삭제되었습니다."
  end

  private

  def set_notice
    @notice = Notice.find(params[:id])
    authorize_notice!
  end

  def authorize_notice!
    return if current_user.admin?

    if @notice.audience_manager_only?
      allowed = current_user.manager? && current_user.group_id == @notice.group_id
    elsif @notice.audience_group?
      allowed = current_user.group_id == @notice.group_id
    else
      allowed = action_name == "show"
    end

    redirect_to notices_path, alert: "접근 권한이 없습니다." unless allowed
  end

  def notice_params
    params.require(:notice).permit(:title, :body, :audience, :group_id)
  end

  def manager_notice_params
    permitted = notice_params
    return permitted if current_user.admin?

    permitted[:audience] = "group"
    permitted[:group_id] = current_user.group_id
    permitted
  end
end
