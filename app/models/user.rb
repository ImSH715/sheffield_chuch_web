class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
       :recoverable, :rememberable, :validatable

  def self.authentication_keys
    [:email]
  end

  belongs_to :group, optional: true
  has_many :notices, dependent: :destroy
  has_many :prayer_requests, dependent: :destroy
  has_many :reading_progresses, dependent: :destroy
  has_many :task_assignments, dependent: :destroy
  has_many :tasks, foreign_key: :created_by_id, dependent: :destroy

  enum :role, {
    user: "user",
    manager: "manager",
    admin: "admin"
  }

  validates :role, inclusion: { in: roles.keys }

  def admin?
    role == "admin"
  end

  def manager?
    role == "manager" || admin?
  end

  def user?
    role == "user"
  end

  def display_name
    name = "#{last_name}#{first_name}".strip
    name.presence || email
  end
end
