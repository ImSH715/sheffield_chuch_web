class MakeGroupIdsNullable < ActiveRecord::Migration[8.0]
  def change
    change_column_null :notices, :group_id, true
    change_column_null :tasks, :group_id, true
    change_column_null :task_assignments, :group_id, true
  end
end
