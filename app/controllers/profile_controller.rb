class ProfileController < ApplicationController
  def index
    @user = current_user
    @group = current_user.group
    @version = BibleVersion.first
    @progresses = current_user.reading_progresses.where(bible_version: @version)

    @today_count = @progresses.today.count
    @week_count = @progresses.this_week.count
    @month_count = @progresses.this_month.count

    @daily_avg = @progresses.where("read_at >= ?", 30.days.ago).group("DATE(read_at)").count.values.sum / 30.0 rescue 0
    @weekly_avg = @daily_avg * 7
    @monthly_avg = @daily_avg * 30

    total_verses = BibleVerse.where(bible_version: @version).count
    read_verses = @progresses.count
    if @daily_avg > 0
      @eta = (total_verses - read_verses) / @daily_avg
      @daily_required = total_verses / 365.0
    end

    @task_assignments = TaskAssignment.where(user: current_user).includes(:task)
  end
end
