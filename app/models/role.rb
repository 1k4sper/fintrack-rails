class Role < ApplicationRecord
  has_many :users, dependent: :restrict_with_error

  validates :name, presence: true
  validates :code, presence: true, uniqueness: true
end
