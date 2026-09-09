class TaskAssignment < ApplicationRecord
  belongs_to :task
  belongs_to :user
  belongs_to :group, optional: true

  validates :user_id, uniqueness: { scope: :task_id }
end
