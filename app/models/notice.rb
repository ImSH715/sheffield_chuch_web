class Notice < ApplicationRecord
  belongs_to :group, optional: true
  belongs_to :user

  enum :audience, {
    church: "church",
    group: "group",
    manager_only: "manager_only"
  }, prefix: true

  validates :title, :body, :audience, presence: true
  validate :group_required_for_group_audiences

  scope :for_church, -> { where(audience: :church) }
  scope :for_group, ->(group_id) { where(audience: :group, group_id: group_id) }
  scope :for_manager, ->(group_id) { where(audience: :manager_only, group_id: group_id) }
  scope :latest, -> { order(created_at: :desc) }

  private

  def group_required_for_group_audiences
    if (audience_group? || audience_manager_only?) && group_id.blank?
      errors.add(:group, "을 선택해주세요")
    end
  end
end
