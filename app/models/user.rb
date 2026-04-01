class User < ApplicationRecord
  has_secure_password

  has_many :days, dependent: :destroy
  has_many :entries, through: :days
  has_many :observations, through: :days

  enum :plan, { free: 0, premium: 1 }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :password, length: { minimum: 8 }, if: -> { new_record? || !password.nil? }
end
