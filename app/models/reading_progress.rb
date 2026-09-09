class ReadingProgress < ApplicationRecord
  belongs_to :user
  belongs_to :bible_version

  scope :today, -> { where("read_at >= ?", Time.current.beginning_of_day) }
  scope :this_week, -> { where("read_at >= ?", Time.current.beginning_of_week) }
  scope :this_month, -> { where("read_at >= ?", Time.current.beginning_of_month) }
end
