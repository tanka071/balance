class Day < ApplicationRecord
  include Sphereable

  broadcasts_to ->(day) { [day.user, "days"] }, inserts_by: :prepend

  belongs_to :user
  has_many :entries, dependent: :destroy
  has_many :observations, dependent: :destroy

  accepts_nested_attributes_for :entries, reject_if: :all_blank, allow_destroy: true

  enum :processing_status, { pending: 0, processing: 1, completed: 2, failed: 3 }

  validates :date, presence: true, uniqueness: { scope: :user_id }

  before_save :set_day_of_week, if: -> { date.present? && date_changed? }

  RUSSIAN_DAY_NAMES = %w[Воскресенье Понедельник Вторник Среда Четверг Пятница Суббота].freeze

  def recalculate_sphere_scores!
    scores = entries.group(:sphere).count
    update!(sphere_scores: scores)
  end

  def normalized_scores
    scores = sphere_scores
    scores = JSON.parse(scores) if scores.is_a?(String)
    return {} if scores.blank?

    max = scores.values.map(&:to_i).max
    return {} if max.zero?

    scores.transform_values { |v| (v.to_f / max * 100).round }
  end

  private

  def set_day_of_week
    self.day_of_week = RUSSIAN_DAY_NAMES[date.wday]
  end
end
