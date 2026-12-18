# FinTrack (Ruby on Rails) — старт проекта

Учебный проект: личные финансы (FinTrack).

## Что есть в этой версии (начальный коммит)
- Каркас Rails-приложения (конфиг, структура MVC).
- PostgreSQL-настройка (`config/database.yml`).
- Миграции БД (создание структуры таблиц) в `db/migrate`.
- Модели домена в `app/models`.
- `db/seeds.rb` для начальных справочников.

## Запуск (локально, Docker)
```bash
docker compose up --build
```
