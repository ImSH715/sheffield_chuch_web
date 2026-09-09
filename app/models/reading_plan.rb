class ReadingPlan < ApplicationRecord
  has_many :reading_plan_days, dependent: :destroy
end
