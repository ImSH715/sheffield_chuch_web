class TasksController < ApplicationController
  def index
    if current_user.admin?
      @tasks = Task.all.latest
    elsif current_user.manager? && current_user.group
      @tasks = Task.where(scope: :church_scope)
                    .where("group_id = ? OR group_id IS NULL", current_user.group_id)
                     .or(Task.where(created_by: current_user))
                     .latest
    else
      @tasks = Task.joins(:task_assignments)
                    .where(task_assignments: { user_id: current_user.id })
                    .latest
    end

    @my_assignments = TaskAssignment.where(user: current_user).includes(:task)
  end

  def complete
    @task = Task.find(params[:id])
    assignment = @task.task_assignments.find_by(user: current_user)
    unless current_user.admin? || assignment
      redirect_to tasks_path, alert: "배정된 활동만 완수할 수 있습니다."
      return
    end

    assignment ||= @task.task_assignments.build(user: current_user, group: current_user.group)
    assignment.completed_at = Time.current
    if assignment.save
      redirect_to tasks_path, notice: "활동을 완수했습니다!"
    else
      redirect_to tasks_path, alert: "완수 처리 중 오류가 발생했습니다."
    end
  end
end
