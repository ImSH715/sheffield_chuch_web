class BibleVersion < ApplicationRecord
  has_many :bible_verses, dependent: :destroy
  has_many :reading_progresses, dependent: :destroy
end
