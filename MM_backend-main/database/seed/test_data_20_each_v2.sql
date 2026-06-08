-- Тестовые данные v2: по 20 строк на каждую таблицу.
-- Требует уже созданной схемы из БД_МалыйМатфак_v2.sql.
-- Изменения: добавлено поле user_type при вставке в user_info.

-- 1. user_info (60 записей: 20 для родителей, 20 для детей, 20 для учителей)
--    Первые 20 (i=1..20) → parent, следующие 20 (i=21..40) → child, последние 20 (i=41..60) → teacher
WITH u AS (
  SELECT i,
         ('00000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS uid,
         'Name'||i AS name,
         'Surname'||i AS surname,
         'Patr'||i AS patronymic,
         'user'||i AS username,
         'pass'||lpad(i::text,4,'0') AS password,
         '+7000000'||lpad(i::text,4,'0') AS phone,
         'user'||i||'@example.com' AS email,
         'Address '||i AS address,
         CASE
           WHEN i <= 20 THEN 'parent'::user_type_enum
           WHEN i <= 40 THEN 'child'::user_type_enum
           ELSE 'teacher'::user_type_enum
         END AS user_type
  FROM generate_series(1,60) i
)
INSERT INTO "user_info"(id, name, surname, patronymic, username, password, phone, email, address, temp_password, is_active, user_type)
SELECT uid, name, surname, patronymic, username, password, phone, email, address, false, true, user_type
FROM u;

-- 2. parent (20)
WITH p AS (
  SELECT i,
         ('10000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS pid,
         ('00000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS user_id
  FROM generate_series(1,20) i
)
INSERT INTO "parent"(id, user_id)
SELECT pid, user_id FROM p;

-- 3. child (20) используют user_info 21-40 и parent 1-20
WITH c AS (
  SELECT i,
         ('20000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS cid,
         ('10000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS parent_id,
         ('00000000-0000-0000-0000-'||lpad((i+20)::text,12,'0'))::uuid AS user_id,
         5 + (i % 3) AS class_number
  FROM generate_series(1,20) i
)
INSERT INTO "child"(id, parent_id, user_id, school_name, class_number, birth_day)
SELECT cid, parent_id, user_id, 'Школа №'||(10 + i), class_number, ('2011-01-01'::date + (i||' days')::interval)::date
FROM c;

-- 4. teacher (20) используют user_info 41-60
WITH t AS (
  SELECT i,
         ('30000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS tid,
         ('00000000-0000-0000-0000-'||lpad((i+40)::text,12,'0'))::uuid AS user_id,
         3 + (i % 7) AS exp
  FROM generate_series(1,20) i
)
INSERT INTO "teacher"(id, user_id, work_experience, work_place, teacher_type)
SELECT tid, user_id, exp, 'Школа №'||(20 + i), CASE WHEN i % 2 = 0 THEN 'main'::teacher_type ELSE 'assistant'::teacher_type END
FROM t;

-- 5. course (20)
WITH crs AS (
  SELECT i,
         ('40000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS cid
  FROM generate_series(1,20) i
)
INSERT INTO "course"(id, name_course, min_class, max_class, max_students, description)
SELECT cid, 'Курс '||i, 5, 9, 25, 'Описание курса '||i
FROM crs;

-- 6. group (20) — привязаны по кругу к курсам
WITH g AS (
  SELECT i,
         ('50000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS gid,
         ('40000000-0000-0000-0000-'||lpad(((i-1) % 20 + 1)::text,12,'0'))::uuid AS course_id
  FROM generate_series(1,20) i
)
INSERT INTO "group"(id, group_type, course_id, year, day_of_week, time_set, closure_date)
SELECT gid,
       CASE WHEN i % 2 = 0 THEN 'basic'::group_type ELSE 'advanced'::group_type END,
       course_id,
       '2024-09-01',
       'День '||((i % 7)+1),
       lpad((8 + (i % 6))::text,2,'0')||':00',
       NULL
FROM g;

-- 7. course_teacher (20) — связывают учителей и группы
WITH ct AS (
  SELECT i,
         ('60000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS ctid,
         ('30000000-0000-0000-0000-'||lpad(((i-1) % 20 + 1)::text,12,'0'))::uuid AS teacher_id,
         ('50000000-0000-0000-0000-'||lpad(((i-1) % 20 + 1)::text,12,'0'))::uuid AS group_id
  FROM generate_series(1,20) i
)
INSERT INTO "course_teacher"(id, teacher_id, group_id)
SELECT ctid, teacher_id, group_id FROM ct;

-- 8. study_room (20)
WITH r AS (
  SELECT i,
         ('70000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS rid
  FROM generate_series(1,20) i
)
INSERT INTO "study_room"(id, number_room, is_multimedia, max_students, count_pc, address)
SELECT rid, 100 + i, (i % 2 = 0), 20 + (i % 6), 10 + (i % 5), 'Адрес '||i
FROM r;

-- 9. lesson (20)
WITH l AS (
  SELECT i,
         ('80000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS lid,
         ('50000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS group_id,
         ('70000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS room_id
  FROM generate_series(1,20) i
)
INSERT INTO "lesson"(id, group_id, lesson_date, lesson_topic, homework, materials_url, comment, study_room_id)
SELECT lid,
       group_id,
       (CURRENT_DATE + (i || ' days')::interval)::date,
       'Тема '||i,
       'Д/з '||i,
       'http://example.com/materials/'||i,
       'Комментарий '||i,
       room_id
FROM l;

-- Дополнительные занятия
INSERT INTO "lesson"(id, group_id, lesson_date, lesson_topic, homework, materials_url, comment, study_room_id)
VALUES
  ('80000000-0000-0000-0000-000000000021', '50000000-0000-0000-0000-000000000001', CURRENT_DATE, 'Занятие сегодня', 'Д/з на сегодня', 'http://example.com/materials/today', 'Занятие на сегодня', '70000000-0000-0000-0000-000000000001'),
  ('80000000-0000-0000-0000-000000000022', '50000000-0000-0000-0000-000000000002', CURRENT_DATE + 3, 'Занятие через 3 дня', 'Д/з через 3 дня', 'http://example.com/materials/3d', 'Занятие через 3 дня', '70000000-0000-0000-0000-000000000002'),
  ('80000000-0000-0000-0000-000000000023', '50000000-0000-0000-0000-000000000003', CURRENT_DATE + 7, 'Занятие через 7 дней', 'Д/з через 7 дней', 'http://example.com/materials/7d', 'Занятие через 7 дней', '70000000-0000-0000-0000-000000000003'),
  ('80000000-0000-0000-0000-000000000024', '50000000-0000-0000-0000-000000000004', CURRENT_DATE + 14, 'Занятие через 14 дней', 'Д/з через 14 дней', 'http://example.com/materials/14d', 'Занятие через 14 дней', '70000000-0000-0000-0000-000000000004'),
  ('80000000-0000-0000-0000-000000000025', '50000000-0000-0000-0000-000000000005', CURRENT_DATE + 21, 'Занятие через 21 день', 'Д/з через 21 день', 'http://example.com/materials/21d', 'Занятие через 21 день', '70000000-0000-0000-0000-000000000005'),
  ('80000000-0000-0000-0000-000000000026', '50000000-0000-0000-0000-000000000006', CURRENT_DATE + 30, 'Занятие через 30 дней', 'Д/з через 30 дней', 'http://example.com/materials/30d', 'Занятие через 30 дней', '70000000-0000-0000-0000-000000000006');

-- 10. attendance (20)
WITH a AS (
  SELECT i,
         ('90000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS aid,
         ('80000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS lesson_id
  FROM generate_series(1,20) i
)
INSERT INTO "attendance"(id, lesson_id, is_present, comment)
SELECT aid, lesson_id, (i % 2 = 0), CASE WHEN i % 2 = 0 THEN 'Был' ELSE 'Отсутствовал' END
FROM a;

-- Дополнительные записи посещаемости
INSERT INTO "attendance"(id, lesson_id, is_present, comment)
VALUES
  ('90000000-0000-0000-0000-000000000021', '80000000-0000-0000-0000-000000000021', true, 'Был на занятии сегодня'),
  ('90000000-0000-0000-0000-000000000022', '80000000-0000-0000-0000-000000000022', true, 'Будет через 3 дня'),
  ('90000000-0000-0000-0000-000000000023', '80000000-0000-0000-0000-000000000023', false, 'Будет через 7 дней'),
  ('90000000-0000-0000-0000-000000000024', '80000000-0000-0000-0000-000000000024', true, 'Будет через 14 дней'),
  ('90000000-0000-0000-0000-000000000025', '80000000-0000-0000-0000-000000000025', true, 'Будет через 21 день'),
  ('90000000-0000-0000-0000-000000000026', '80000000-0000-0000-0000-000000000026', false, 'Будет через 30 дней');

-- 11. group_child (20)
WITH gc AS (
  SELECT i,
         ('a0000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS gcid,
         ('50000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS group_id,
         ('20000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS child_id
  FROM generate_series(1,20) i
)
INSERT INTO "group_child"(id, group_id, child_id, application_date)
SELECT gcid, group_id, child_id, ('2024-08-01'::date + (i || ' days')::interval)::date
FROM gc;

-- 12. child_knowledge (20)
WITH ck AS (
  SELECT i,
         ('a1000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS ckid,
         ('20000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS child_id
  FROM generate_series(1,20) i
)
INSERT INTO "child_knowledge"(id, child_id, knowledge)
SELECT ckid, child_id, 'Знание #'||i FROM ck;

-- 13. application (20)
WITH ap AS (
  SELECT i,
         ('a2000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS appid,
         ('20000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS child_id,
         ('a1000000-0000-0000-0000-'||lpad(i::text,12,'0'))::uuid AS knowledge_id,
         ('40000000-0000-0000-0000-'||lpad(((i-1) % 20 + 1)::text,12,'0'))::uuid AS course_id
  FROM generate_series(1,20) i
)
INSERT INTO "application"(id, is_accept, child_id, knowledge_id, course_id)
SELECT appid, (i % 2 = 0), child_id, knowledge_id, course_id FROM ap;
