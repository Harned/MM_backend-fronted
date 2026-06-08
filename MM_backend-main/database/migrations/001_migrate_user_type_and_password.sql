-- Миграция: расширение поля password и добавление user_type
-- Дата: 2026-02-23
-- Описание:
--   1. Расширяет поле password в таблице user_info с varchar(16) до varchar(200)
--   2. Создаёт перечисление user_type_enum (parent, child, teacher)
--   3. Добавляет поле user_type в таблицу user_info

-- ============================================================
-- 1. Расширение поля password до 200 символов
-- ============================================================
ALTER TABLE "user_info"
  ALTER COLUMN "password" TYPE varchar(200);

-- ============================================================
-- 2. Создание перечисления для типа пользователя
-- ============================================================
CREATE TYPE user_type_enum AS ENUM ('parent', 'child', 'teacher');

-- ============================================================
-- 3. Добавление поля user_type в таблицу user_info
-- ============================================================
ALTER TABLE "user_info"
  ADD COLUMN "user_type" user_type_enum;

-- ============================================================
-- 4. (Опционально) Заполнение user_type для существующих данных
--    на основе связей с таблицами parent, child, teacher
-- ============================================================
UPDATE "user_info" u
  SET "user_type" = 'parent'
  WHERE EXISTS (SELECT 1 FROM "parent" p WHERE p.user_id = u.id);

UPDATE "user_info" u
  SET "user_type" = 'child'
  WHERE EXISTS (SELECT 1 FROM "child" c WHERE c.user_id = u.id);

UPDATE "user_info" u
  SET "user_type" = 'teacher'
  WHERE EXISTS (SELECT 1 FROM "teacher" t WHERE t.user_id = u.id);
