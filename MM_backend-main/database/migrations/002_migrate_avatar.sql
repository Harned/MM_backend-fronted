-- Миграция v3: добавление поля avatar_url в таблицу user_info
-- Дата: 2026-02-23
-- Описание:
--   Добавляет поле avatar_url для хранения ссылки (URL/путь) на аватарку.
--   Картинка хранится внешне (на сервере, CDN или файловой системе),
--   а в БД лежит только указатель на неё. Если файл по ссылке обновится —
--   аватарка обновится у всех пользователей, ссылающихся на этот адрес.
--
--   По умолчанию всем уставливается стандартная аватарка '/avatars/default.png'.

-- ============================================================
-- 1. Добавление поля avatar_url
-- ============================================================
ALTER TABLE "user_info"
  ADD COLUMN "avatar_url" varchar(500) DEFAULT '/avatars/default.png';

-- ============================================================
-- 2. (Опционально) Проставить конкретные аватарки по типу пользователя
-- ============================================================
UPDATE "user_info"
  SET "avatar_url" = '/avatars/parent_default.png'
  WHERE "user_type" = 'parent';

UPDATE "user_info"
  SET "avatar_url" = '/avatars/child_default.png'
  WHERE "user_type" = 'child';

UPDATE "user_info"
  SET "avatar_url" = '/avatars/teacher_default.png'
  WHERE "user_type" = 'teacher';
