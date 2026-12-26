# FinTrack (Ruby on Rails)

Учебное web-приложение для учёта личных финансов.

**Тема:** FinTrack — расходы, доходы, бюджеты, отчёты и справочники.  
**Стек:** Ruby on Rails 7.1 (MVC), PostgreSQL, ActiveRecord migrations, REST API.

## Что реализовано

- Веб-интерфейс для обычного пользователя (вход/регистрация, понятные формы и списки).
- MVC-структура: модели, контроллеры, представления.
- PostgreSQL + миграции (`db/migrate`).
- 12 таблиц предметной области: `roles, currencies, users, payment_methods, categories, merchants, accounts, expenses, incomes, budgets, tags, expense_tags`.
- Связанные данные показываются названиями (категория, счёт, валюта, способ оплаты, контрагент, теги), а не ID.
- REST API (`/api/v1/...`) с авторизацией по токену.
- Экспорт отчёта по расходам в CSV.
- Автоматические тесты (`test/`).

## Быстрый запуск (Docker)

Требуется Docker Desktop.

```powershell
docker compose up --build
```

После запуска открыть: http://localhost:3000

Демо-вход (создаётся `db/seeds.rb`):
- Email: `demo@fintrack.local`
- Пароль: `password123`

## Проверка работы

1. Войти под демо-пользователем.
2. Добавить расход/доход (в формах справочники выбираются по названиям).
3. Проверить фильтры и отчёты (`/reports`), скачать CSV.
4. Проверить справочники: категории, счета, контрагенты, теги, способы оплаты.

## REST API (кратко)

- `POST /api/v1/login` — получить токен  
  тело: `{"email":"demo@fintrack.local","password":"password123"}`
- Далее заголовок: `Authorization: Bearer <token>`
- CRUD: `/api/v1/expenses`, `/incomes`, `/categories`, `/accounts`, `/budgets`, `/merchants`, `/tags`, `/payment-methods`
- Сводка: `GET /api/v1/summary?from=2026-04-01&to=2026-04-30`

## Тесты

```powershell
docker compose run --rm web bin/rails test
```

## Деплой

Подробная инструкция: [ИНСТРУКЦИЯ_ДЕПЛОЙ.md](./ИНСТРУКЦИЯ_ДЕПЛОЙ.md).
