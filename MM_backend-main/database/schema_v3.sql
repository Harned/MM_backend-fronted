-- Полная схема БД «Малый Матфак» — версия 3
-- Изменения по сравнению с v2:
--   1. Добавлено поле avatar_url varchar(500) в таблицу user_info
--      Хранит URL/путь к файлу аватарки (картинка лежит на сервере/CDN,
--      в БД — только указатель). Если файл по ссылке обновится,
--      аватарка автоматически «синхронизируется».
-- Изменения v2 (сохранены):
--   - password: varchar(200)
--   - user_type: user_type_enum (parent, child, teacher)

-- Очистка (опционально)
DROP TABLE IF EXISTS "attendance" CASCADE;
DROP TABLE IF EXISTS "lesson" CASCADE;
DROP TABLE IF EXISTS "course_teacher" CASCADE;
DROP TABLE IF EXISTS "group_child" CASCADE;
DROP TABLE IF EXISTS "group" CASCADE;
DROP TABLE IF EXISTS "course" CASCADE;
DROP TABLE IF EXISTS "study_room" CASCADE;
DROP TABLE IF EXISTS "application" CASCADE;
DROP TABLE IF EXISTS "child_knowledge" CASCADE;
DROP TABLE IF EXISTS "teacher" CASCADE;
DROP TABLE IF EXISTS "child" CASCADE;
DROP TABLE IF EXISTS "parent" CASCADE;
DROP TABLE IF EXISTS "user_info" CASCADE;
DROP TYPE IF EXISTS teacher_type CASCADE;
DROP TYPE IF EXISTS group_type CASCADE;
DROP TYPE IF EXISTS user_type_enum CASCADE;

-- Перечисления
CREATE TYPE teacher_type AS ENUM ('main', 'assistant');
CREATE TYPE group_type AS ENUM ('basic', 'advanced');
CREATE TYPE user_type_enum AS ENUM ('parent', 'child', 'teacher', 'admin', 'methodist');

CREATE TABLE "user_info" (
  "id" uuid PRIMARY KEY,
  "application_id" uuid,
  "name" varchar(100),
  "surname" varchar(100),
  "patronymic" varchar(100),
  "username" varchar(100),
  "password" varchar(200),
  "phone" varchar(16),
  "email" varchar(254),
  "address" varchar,
  "temp_password" boolean DEFAULT true,
  "is_active" bool DEFAULT false,
  "user_type" user_type_enum,
  "avatar_url" varchar(500) DEFAULT '/avatars/default.png'
);

CREATE TABLE "parent" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid UNIQUE REFERENCES "user_info" ("id")
);

CREATE TABLE "child" (
  "id" uuid PRIMARY KEY,
  "parent_id" uuid REFERENCES "parent" ("id"),
  "user_id" uuid UNIQUE REFERENCES "user_info" ("id"),
  "school_name" varchar(100),
  "class_number" int,
  "birth_day" date
);

CREATE TABLE "teacher" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid UNIQUE REFERENCES "user_info" ("id"),
  "work_experience" int,
  "work_place" varchar(100),
  "teacher_type" teacher_type
);

CREATE TABLE "course" (
  "id" uuid PRIMARY KEY,
  "name_course" varchar(100),
  "min_class" int,
  "max_class" int,
  "max_students" int,
  "description" text
);

CREATE TABLE "group" (
  "id" uuid PRIMARY KEY,
  "group_type" group_type,
  "course_id" uuid REFERENCES "course" ("id"),
  "year" date,
  "day_of_week" varchar(100),
  "time_set" varchar(100),
  "closure_date" date
);

CREATE TABLE "course_teacher" (
  "id" uuid PRIMARY KEY,
  "teacher_id" uuid REFERENCES "teacher" ("id"),
  "group_id" uuid REFERENCES "group" ("id")
);

CREATE TABLE "study_room" (
  "id" uuid PRIMARY KEY,
  "number_room" int,
  "is_multimedia" boolean,
  "max_students" int,
  "count_pc" int,
  "address" varchar(100)
);

CREATE TABLE "lesson" (
  "id" uuid PRIMARY KEY,
  "group_id" uuid REFERENCES "group" ("id"),
  "lesson_date" date,
  "lesson_topic" varchar(200),
  "homework" text,
  "materials_url" varchar,
  "comment" text,
  "study_room_id" uuid REFERENCES "study_room" ("id")
);

CREATE TABLE "attendance" (
  "id" uuid PRIMARY KEY,
  "lesson_id" uuid REFERENCES "lesson" ("id"),
  "is_present" boolean DEFAULT false,
  "comment" text
);

CREATE TABLE "group_child" (
  "id" uuid PRIMARY KEY,
  "group_id" uuid REFERENCES "group" ("id"),
  "child_id" uuid REFERENCES "child" ("id"),
  "application_date" date
);

CREATE TABLE "child_knowledge" (
  "id" uuid PRIMARY KEY,
  "child_id" uuid REFERENCES "child" ("id"),
  "knowledge" varchar
);

CREATE TABLE "application" (
  "id" uuid PRIMARY KEY,
  "is_accept" bool DEFAULT false,
  "child_id" uuid REFERENCES "child" ("id"),
  "knowledge_id" uuid REFERENCES "child_knowledge" ("id"),
  "course_id" uuid REFERENCES "course" ("id")
);

-- Тестовые данные (с avatar_url)
INSERT INTO "user_info" ("id", "name", "surname", "patronymic", "username", "password", "phone", "email", "address", "temp_password", "is_active", "user_type", "avatar_url") VALUES
('11111111-1111-1111-1111-111111111111', 'Анна', 'Иванова', 'Сергеевна', 'parent1', 'pass1234', '+70000000001', 'parent1@example.com', 'ул. Первая, 1', false, true, 'parent', '/avatars/parent_default.png'),
('22222222-2222-2222-2222-222222222222', 'Пётр', 'Иванов', 'Петрович', 'child1', 'pass1234', '+70000000002', 'child1@example.com', 'ул. Первая, 1', false, true, 'child', '/avatars/child_default.png'),
('33333333-3333-3333-3333-333333333333', 'Мария', 'Сидорова', 'Ильинична', 'child2', 'pass1234', '+70000000003', 'child2@example.com', 'ул. Вторая, 5', false, true, 'child', '/avatars/child_default.png'),
('44444444-4444-4444-4444-444444444444', 'Алексей', 'Петров', 'Игоревич', 'teacher1', 'pass1234', '+70000000004', 'teacher1@example.com', 'ул. Учительская, 10', false, true, 'teacher', '/avatars/teacher_default.png');

INSERT INTO "parent" ("id", "user_id") VALUES
('a0a0a0a0-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111');

INSERT INTO "child" ("id", "parent_id", "user_id", "school_name", "class_number", "birth_day") VALUES
('b0b0b0b0-0000-0000-0000-000000000001', 'a0a0a0a0-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222', 'Школа №1', 6, '2013-04-15'),
('b0b0b0b0-0000-0000-0000-000000000002', 'a0a0a0a0-0000-0000-0000-000000000001', '33333333-3333-3333-3333-333333333333', 'Школа №1', 7, '2012-09-10');

INSERT INTO "teacher" ("id", "user_id", "work_experience", "work_place", "teacher_type") VALUES
('c0c0c0c0-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', 5, 'Лицей №2', 'main');

INSERT INTO "course" ("id", "name_course", "min_class", "max_class", "max_students", "description") VALUES
('d0d0d0d0-0000-0000-0000-000000000001', 'Математика', 5, 7, 20, 'Базовый курс математики');

INSERT INTO "group" ("id", "group_type", "course_id", "year", "day_of_week", "time_set", "closure_date") VALUES
('e0e0e0e0-0000-0000-0000-000000000001', 'basic', 'd0d0d0d0-0000-0000-0000-000000000001', '2024-09-01', 'Суббота', '10:00', NULL);

INSERT INTO "course_teacher" ("id", "teacher_id", "group_id") VALUES
('f0f0f0f0-0000-0000-0000-000000000001', 'c0c0c0c0-0000-0000-0000-000000000001', 'e0e0e0e0-0000-0000-0000-000000000001');

INSERT INTO "study_room" ("id", "number_room", "is_multimedia", "max_students", "count_pc", "address") VALUES
('a1a1a1a1-1111-1111-1111-111111111111', 101, true, 25, 12, 'ул. Учебная, 3');

INSERT INTO "lesson" ("id", "group_id", "lesson_date", "lesson_topic", "homework", "materials_url", "comment", "study_room_id") VALUES
('b1b1b1b1-1111-1111-1111-111111111111', 'e0e0e0e0-0000-0000-0000-000000000001', '2024-09-07', 'Введение в алгебру', '№1 из тетради', 'http://example.com/materials/1', 'Первое занятие', 'a1a1a1a1-1111-1111-1111-111111111111'),
('b1b1b1b1-1111-1111-1111-111111111112', 'e0e0e0e0-0000-0000-0000-000000000001', '2024-09-14', 'Делители и кратные', '№2 из тетради', 'http://example.com/materials/2', 'Второе занятие', 'a1a1a1a1-1111-1111-1111-111111111111');

INSERT INTO "attendance" ("id", "lesson_id", "is_present", "comment") VALUES
('c1c1c1c1-1111-1111-1111-111111111111', 'b1b1b1b1-1111-1111-1111-111111111111', true, 'Был'),
('c1c1c1c1-1111-1111-1111-111111111112', 'b1b1b1b1-1111-1111-1111-111111111112', false, 'Болел');

INSERT INTO "group_child" ("id", "group_id", "child_id", "application_date") VALUES
('d1d1d1d1-1111-1111-1111-111111111111', 'e0e0e0e0-0000-0000-0000-000000000001', 'b0b0b0b0-0000-0000-0000-000000000001', '2024-08-20'),
('d1d1d1d1-1111-1111-1111-111111111112', 'e0e0e0e0-0000-0000-0000-000000000001', 'b0b0b0b0-0000-0000-0000-000000000002', '2024-08-21');

INSERT INTO "child_knowledge" ("id", "child_id", "knowledge") VALUES
('e1e1e1e1-1111-1111-1111-111111111111', 'b0b0b0b0-0000-0000-0000-000000000001', 'Знает таблицу умножения'),
('e1e1e1e1-1111-1111-1111-111111111112', 'b0b0b0b0-0000-0000-0000-000000000002', 'Начальные навыки алгебры');

INSERT INTO "application" ("id", "is_accept", "child_id", "knowledge_id", "course_id") VALUES
('f1f1f1f1-1111-1111-1111-111111111111', true, 'b0b0b0b0-0000-0000-0000-000000000001', 'e1e1e1e1-1111-1111-1111-111111111111', 'd0d0d0d0-0000-0000-0000-000000000001'),
('f1f1f1f1-1111-1111-1111-111111111112', true, 'b0b0b0b0-0000-0000-0000-000000000002', 'e1e1e1e1-1111-1111-1111-111111111112', 'd0d0d0d0-0000-0000-0000-000000000001');
