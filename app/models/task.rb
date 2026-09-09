class Task < ApplicationRecord
  belongs_to :group, optional: true
  belongs_to :created_by, class_name: "User"
  has_many :task_assignments, dependent: :destroy

  enum :scope, {
    personal: "personal",
    group_scope: "group_scope",
    church_scope: "church_scope"
  }

  scope :latest, -> { order(created_at: :desc) }
  validates :title, :scope, presence: true

  def completed_count
    task_assignments.where.not(completed_at: nil).count
  end

  def total_count
    task_assignments.count
  end

  def participation_rate
    return 0 if total_count == 0
    (completed_count.to_f / total_count * 100).round
  end
end
