class User < ApplicationRecord
  has_secure_password

  belongs_to :role
  belongs_to :default_currency, class_name: "Currency", optional: true

  has_many :categories, dependent: :destroy
  has_many :merchants, dependent: :destroy
  has_many :accounts, dependent: :destroy
  has_many :expenses, dependent: :destroy
  has_many :incomes, dependent: :destroy
  has_many :budgets, dependent: :destroy
  has_many :tags, dependent: :destroy

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :password, length: { minimum: 6 }, if: -> { password.present? || new_record? }

  before_create :ensure_api_token

  def ensure_api_token
    self.api_token ||= SecureRandom.hex(24)
  end

  def admin?
    role&.code == "admin"
  end
end
