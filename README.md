# Малый Матфак: backend + frontend

Монорепозиторий объединяет Flask backend (`MM_backend-main`) и React/Vite frontend (`MM_web_page-web-front`).

## Локальный запуск

1. Установить зависимости:

```bash
npm run setup
```

2. Запустить Postgres, backend и frontend:

```bash
npm run dev
```

После запуска:

- Frontend: http://localhost:5173
- Backend API: http://localhost:5050
- Health через frontend proxy: http://localhost:5173/api/health
- Swagger JSON: http://localhost:5050/swagger

## Тестовый вход

Локальный seed создаёт пользователей `user1` ... `user60`.

Пример родителя:

- login: `user1`
- password: `pass0001`

При первом успешном входе plaintext-пароль из seed автоматически мигрирует в Argon2 hash.

## Полезные команды

```bash
npm run build
npm --prefix MM_web_page-web-front run test:run
docker compose ps
docker compose down
```
