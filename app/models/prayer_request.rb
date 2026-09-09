class PrayerRequest < ApplicationRecord
  belongs_to :group
  belongs_to :user
  belongs_to :written_for, class_name: "User"

  scope :latest, -> { order(created_at: :desc) }

  validates :title, :body, presence: true
end
