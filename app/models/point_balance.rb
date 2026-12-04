# A points balance as read off an issuer or airline site. Each update adds a
# row; the newest row per holder + program is the current balance and the
# anchor PointBalance::Estimator adds earned points to.
#
# `program` is a catalog key, or a free-text name for a program the catalog
# does not list; those carry their own `unit` (points or cash).
class PointBalance < ApplicationRecord
  # Balances older than this show as stale on the Cards page.
  STALE_AFTER = 30.days
  UNITS = %w[points cash].freeze

  belongs_to :family

  normalizes :holder, :program, :note, :unit, with: ->(value) { value.strip.presence }

  before_validation :inherit_unit

  validates :holder, :program, :as_of, presence: true
  validates :balance, numericality: { greater_than_or_equal_to: 0 }
  validates :unit, inclusion: { in: UNITS }, unless: :catalog_program

  scope :for_holder, ->(holder) { where(holder: holder) }

  # Newest row per program for a holder.
  def self.latest
    where(id: select("DISTINCT ON (holder, program) id").order(:holder, :program, as_of: :desc, created_at: :desc))
  end

  def catalog_program
    RewardCard::Catalog.program(program)
  end

  def program_name
    catalog_program&.name || program
  end

  def cash?
    catalog_program ? catalog_program.cash? : unit == "cash"
  end

  private
    # A new balance for a custom program keeps the unit it was first entered with.
    def inherit_unit
      return if catalog_program || unit.present? || family.nil? || program.blank?

      self.unit = family.point_balances.where(program: program).where.not(unit: nil).order(created_at: :desc).pick(:unit)
    end
end
