class Admin::DashboardController < Admin::BaseController
  def index
    @total_users = User.count
    @pending_users = User.where(approved: false).count
    @total_groups = Group.count
    @total_tasks = Task.count
    @church_notices = Notice.for_church.count
  end
end
