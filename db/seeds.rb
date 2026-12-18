# frozen_string_literal: true

puts "Seeding FinTrack..."

admin_role = Role.find_or_create_by!(code: "admin") { |r| r.name = "Администратор" }
user_role  = Role.find_or_create_by!(code: "user")  { |r| r.name = "Пользователь" }

rub = Currency.find_or_create_by!(code: "RUB") { |c| c.name = "Российский рубль"; c.symbol = "₽" }
usd = Currency.find_or_create_by!(code: "USD") { |c| c.name = "Доллар США"; c.symbol = "$" }
eur = Currency.find_or_create_by!(code: "EUR") { |c| c.name = "Евро"; c.symbol = "€" }

["Наличные", "Банковская карта", "СБП / перевод", "Электронный кошелёк"].each do |name|
  PaymentMethod.find_or_create_by!(name: name) { |pm| pm.active = true }
end

demo = User.find_or_initialize_by(email: "demo@fintrack.local")
if demo.new_record?
  demo.name = "Демо пользователь"
  demo.password = "password123"
  demo.password_confirmation = "password123"
  demo.role = user_role
  demo.default_currency = rub
  demo.save!
  puts "Created demo user: demo@fintrack.local / password123"
end

# Default categories for demo user
[
  ["Продукты", "expense", "#22c55e"],
  ["Транспорт", "expense", "#3b82f6"],
  ["Жильё", "expense", "#0ea5e9"],
  ["Здоровье", "expense", "#ef4444"],
  ["Развлечения", "expense", "#a855f7"],
  ["Одежда", "expense", "#f97316"],
  ["Подписки", "expense", "#6366f1"],
  ["Другое", "expense", "#94a3b8"],
  ["Зарплата", "income", "#16a34a"],
  ["Фриланс", "income", "#10b981"],
  ["Подарок", "income", "#14b8a6"]
].each do |name, kind, color|
  demo.categories.find_or_create_by!(name: name, kind: kind) { |c| c.color = color }
end

# Default account
account = demo.accounts.find_or_create_by!(name: "Основная карта") do |a|
  a.account_type = "card"
  a.currency = rub
  a.balance = 0
end
wallet = demo.accounts.find_or_create_by!(name: "Наличные") do |a|
  a.account_type = "cash"
  a.currency = rub
  a.balance = 0
end

# Sample merchants/tags
["Пятёрочка", "Магнит", "Яндекс Go", "Аптека", "Ozon"].each do |name|
  demo.merchants.find_or_create_by!(name: name)
end
["семья", "работа", "подарок"].each do |name|
  demo.tags.find_or_create_by!(name: name)
end

# Sample operations (only if empty)
if demo.expenses.none?
  food = demo.categories.find_by!(name: "Продукты", kind: "expense")
  transport = demo.categories.find_by!(name: "Транспорт", kind: "expense")
  fun = demo.categories.find_by!(name: "Развлечения", kind: "expense")
  salary_cat = demo.categories.find_by!(name: "Зарплата", kind: "income")
  card_pm = PaymentMethod.find_by!(name: "Банковская карта")
  cash_pm = PaymentMethod.find_by!(name: "Наличные")
  shop = demo.merchants.find_by!(name: "Пятёрочка")
  ozon = demo.merchants.find_by!(name: "Ozon")

  demo.expenses.create!(category: food, account: account, payment_method: card_pm, merchant: shop, currency: rub,
    amount: 1250.50, spent_on: Date.current - 2.days, description: "Продукты на неделю")
  demo.expenses.create!(category: transport, account: wallet, payment_method: cash_pm, currency: rub,
    amount: 350.00, spent_on: Date.current - 1.day, description: "Такси")
  demo.expenses.create!(category: fun, account: account, payment_method: card_pm, merchant: ozon, currency: rub,
    amount: 2499.00, spent_on: Date.current - 5.days, description: "Настольная игра")

  demo.incomes.create!(category: salary_cat, account: account, currency: rub,
    amount: 85000.00, received_on: Date.current.beginning_of_month, source: "Работодатель", description: "Зарплата за месяц")

  demo.budgets.create!(category: food, currency: rub, period_month: Date.current.beginning_of_month, limit_amount: 15000)
end

puts "Seed done."
