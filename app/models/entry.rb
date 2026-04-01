class Entry < ApplicationRecord
  include Sphereable

  belongs_to :day

  enum :sphere, SPHERES.keys.each_with_index.to_h { |key, i| [key, i] }

  validates :task, presence: true
  validates :sphere, presence: true

  after_save :recalculate_day_scores
  after_destroy :recalculate_day_scores

  private

  def recalculate_day_scores
    day.recalculate_sphere_scores!
  end
end
