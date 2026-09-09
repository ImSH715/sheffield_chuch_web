class Group < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :notices, dependent: :destroy
  has_many :prayer_requests, dependent: :destroy
  has_many :tasks, dependent: :destroy
  has_many :task_assignments, dependent: :destroy

  def manager
    users.find_by(role: :manager)
  end
end
