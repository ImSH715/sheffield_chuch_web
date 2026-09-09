class Admin::NoticesController < Admin::BaseController
  def index
    @notices = Notice.latest.includes(:group, :user)
  end

  def new
    @notice = Notice.new
  end

  def create
    @notice = current_user.notices.build(notice_params)
    if @notice.save
      redirect_to admin_notices_path, notice: "공지가 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @notice = Notice.find(params[:id])
  end

  def update
    @notice = Notice.find(params[:id])
    if @notice.update(notice_params)
      redirect_to admin_notices_path, notice: "공지가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @notice = Notice.find(params[:id])
    @notice.destroy
    redirect_to admin_notices_path, notice: "공지가 삭제되었습니다."
  end

  private

  def notice_params
    params.require(:notice).permit(:title, :body, :audience, :group_id)
  end
end
