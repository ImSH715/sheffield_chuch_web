class DashboardController < ApplicationController
  def index
    @latest_notice = Notice.for_church.latest.first
    @previous_notices = Notice.for_church.latest.offset(1).limit(5)
    @my_group = current_user.group
    @group_notices = @my_group ? Notice.for_group(@my_group.id).latest.limit(5) : []
    @manager_notices = if current_user.manager? && @my_group
                         Notice.for_manager(@my_group.id).latest.limit(5)
                       else
                         []
                       end
  end
end
