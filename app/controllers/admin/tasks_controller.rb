class Admin::TasksController < Admin::BaseController
  def index
    @tasks = Task.latest.includes(:group, :created_by)
  end

  def new
    @task = Task.new
  end

  def create
    @task = Task.new(task_params)
    @task.created_by = current_user
    if @task.save
      create_assignments!(@task)
      redirect_to admin_tasks_path, notice: "활동이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @task = Task.find(params[:id])
  end

  def update
    @task = Task.find(params[:id])
    if @task.update(task_params)
      @task.task_assignments.destroy_all
      create_assignments!(@task)
      redirect_to admin_tasks_path, notice: "활동이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @task = Task.find(params[:id])
    @task.destroy
    redirect_to admin_tasks_path, notice: "활동이 삭제되었습니다."
  end

  private

  def task_params
    params.require(:task).permit(:title, :description, :scope, :group_id, :start_date, :end_date)
  end

  def create_assignments!(task)
    case task.scope
    when :personal
      if task.group_id
        task.group.users.each do |user|
          TaskAssignment.create!(task: task, user: user, group: task.group)
        end
      else
        User.where(approved: true).find_each do |user|
          TaskAssignment.create!(task: task, user: user, group: user.group)
        end
      end
    when :group_scope
      if task.group_id
        TaskAssignment.create!(task: task, user: task.group.manager || current_user, group: task.group)
      else
        Group.find_each do |group|
          TaskAssignment.create!(task: task, user: group.manager || current_user, group: group)
        end
      end
    when :church_scope
      if task.group_id
        task.group.users.each do |user|
          TaskAssignment.create!(task: task, user: user, group: task.group)
        end
      else
        User.where(approved: true).find_each do |user|
          TaskAssignment.create!(task: task, user: user, group: user.group)
        end
      end
    end
  end
end
