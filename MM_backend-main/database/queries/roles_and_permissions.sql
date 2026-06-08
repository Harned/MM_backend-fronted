-- ============================================================================
-- Создание ролей и прав доступа для системы Малый Матфак Омска
-- ============================================================================
-- Этот скрипт создает роли для трех типов пользователей:
-- 1. Родитель (parent_role)
-- 2. Ребенок (child_role)  
-- 3. Преподаватель (teacher_role)
-- ============================================================================

-- Удаление существующих ролей (если есть)
DROP ROLE IF EXISTS parent_role;
DROP ROLE IF EXISTS child_role;
DROP ROLE IF EXISTS teacher_role;

-- ============================================================================
-- СОЗДАНИЕ РОЛЕЙ
-- ============================================================================

-- Роль для родителей
CREATE ROLE parent_role WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- Роль для детей
CREATE ROLE child_role WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- Роль для преподавателей
CREATE ROLE teacher_role WITH
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    CONNECTION LIMIT -1;

-- ============================================================================
-- СОЗДАНИЕ ПРЕДСТАВЛЕНИЙ (VIEW) ДЛЯ РОДИТЕЛЕЙ
-- ============================================================================

-- Представление: свой аккаунт родителя
CREATE OR REPLACE VIEW parent_own_account AS
SELECT 
    ui.id,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.username,
    ui.phone,
    ui.email,
    ui.address
FROM user_info ui
INNER JOIN parent p ON p.user_id = ui.id
WHERE current_user = 'parent_role' OR 
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND EXISTS (
          SELECT 1 FROM parent p2 
          WHERE p2.user_id = ui.id 
          AND p2.user_id::text = current_setting('app.current_user_id', true)
      ));

-- Представление: дети родителя
CREATE OR REPLACE VIEW parent_children AS
SELECT 
    c.id,
    c.parent_id,
    c.user_id,
    c.school_name,
    c.class_number,
    c.birth_day,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.phone,
    ui.email
FROM child c
INNER JOIN parent p ON p.id = c.parent_id
INNER JOIN user_info ui ON ui.id = c.user_id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND EXISTS (
          SELECT 1 FROM parent p2 
          WHERE p2.id = c.parent_id 
          AND p2.user_id::text = current_setting('app.current_user_id', true)
      ));

-- Представление: группы, где учатся дети родителя
CREATE OR REPLACE VIEW parent_groups AS
SELECT DISTINCT
    g.id,
    g.group_type,
    g.course_id,
    g.year,
    g.day_of_week,
    g.time_set,
    g.closure_date,
    c.name_course,
    c.description
FROM "group" g
INNER JOIN course c ON c.id = g.course_id
INNER JOIN group_child gc ON gc.group_id = g.id
INNER JOIN child ch ON ch.id = gc.child_id
INNER JOIN parent p ON p.id = ch.parent_id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND EXISTS (
          SELECT 1 FROM parent p2 
          WHERE p2.id = ch.parent_id 
          AND p2.user_id::text = current_setting('app.current_user_id', true)
      ));

-- Представление: расписание для групп детей родителя
CREATE OR REPLACE VIEW parent_lessons AS
SELECT DISTINCT
    l.id,
    l.group_id,
    l.lesson_date,
    l.lesson_topic,
    l.homework,
    l.materials_url,
    l.comment,
    l.study_room_id,
    sr.number_room,
    sr.address as room_address,
    g.day_of_week,
    g.time_set,
    c.name_course
FROM lesson l
INNER JOIN "group" g ON g.id = l.group_id
INNER JOIN course c ON c.id = g.course_id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
INNER JOIN group_child gc ON gc.group_id = g.id
INNER JOIN child ch ON ch.id = gc.child_id
INNER JOIN parent p ON p.id = ch.parent_id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND EXISTS (
          SELECT 1 FROM parent p2 
          WHERE p2.id = ch.parent_id 
          AND p2.user_id::text = current_setting('app.current_user_id', true)
      ))
ORDER BY l.lesson_date DESC, g.time_set;

-- Представление: контакты учителей, которые ведут группы детей родителя
CREATE OR REPLACE VIEW parent_teacher_contacts AS
SELECT DISTINCT
    t.id as teacher_id,
    ui.id as user_id,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.phone,
    ui.email,
    t.work_experience,
    t.work_place,
    t.teacher_type,
    g.id as group_id,
    c.name_course
FROM teacher t
INNER JOIN user_info ui ON ui.id = t.user_id
INNER JOIN course_teacher ct ON ct.teacher_id = t.id
INNER JOIN "group" g ON g.id = ct.group_id
INNER JOIN course c ON c.id = g.course_id
INNER JOIN group_child gc ON gc.group_id = g.id
INNER JOIN child ch ON ch.id = gc.child_id
INNER JOIN parent p ON p.id = ch.parent_id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND EXISTS (
          SELECT 1 FROM parent p2 
          WHERE p2.id = ch.parent_id 
          AND p2.user_id::text = current_setting('app.current_user_id', true)
      ));

-- ============================================================================
-- СОЗДАНИЕ ПРЕДСТАВЛЕНИЙ (VIEW) ДЛЯ ДЕТЕЙ
-- ============================================================================

-- Представление: свой аккаунт ребенка
CREATE OR REPLACE VIEW child_own_account AS
SELECT 
    ui.id,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.username,
    ui.phone,
    ui.email,
    ui.address,
    c.school_name,
    c.class_number,
    c.birth_day
FROM user_info ui
INNER JOIN child c ON c.user_id = ui.id
WHERE current_user = 'child_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND c.user_id::text = current_setting('app.current_user_id', true));

-- Представление: группа ребенка
CREATE OR REPLACE VIEW child_own_group AS
SELECT 
    g.id,
    g.group_type,
    g.course_id,
    g.year,
    g.day_of_week,
    g.time_set,
    g.closure_date,
    c.name_course,
    c.description,
    c.min_class,
    c.max_class
FROM "group" g
INNER JOIN course c ON c.id = g.course_id
INNER JOIN group_child gc ON gc.group_id = g.id
INNER JOIN child ch ON ch.id = gc.child_id
WHERE (current_user = 'child_role' OR
       (current_setting('app.current_user_id', true) IS NOT NULL
        AND ch.user_id::text = current_setting('app.current_user_id', true)))
AND gc.child_id = ch.id;

-- Представление: расписание и домашнее задание для группы ребенка
CREATE OR REPLACE VIEW child_lessons AS
SELECT 
    l.id,
    l.group_id,
    l.lesson_date,
    l.lesson_topic,
    l.homework,
    l.materials_url,
    l.comment,
    l.study_room_id,
    sr.number_room,
    sr.address as room_address,
    g.day_of_week,
    g.time_set,
    c.name_course
FROM lesson l
INNER JOIN "group" g ON g.id = l.group_id
INNER JOIN course c ON c.id = g.course_id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
INNER JOIN group_child gc ON gc.group_id = g.id
INNER JOIN child ch ON ch.id = gc.child_id
WHERE (current_user = 'child_role' OR
       (current_setting('app.current_user_id', true) IS NOT NULL
        AND ch.user_id::text = current_setting('app.current_user_id', true)))
AND gc.child_id = ch.id
ORDER BY l.lesson_date DESC, g.time_set;

-- ============================================================================
-- СОЗДАНИЕ ПРЕДСТАВЛЕНИЙ (VIEW) ДЛЯ ПРЕПОДАВАТЕЛЕЙ
-- ============================================================================

-- Представление: дети в группах преподавателя
CREATE OR REPLACE VIEW teacher_children AS
SELECT DISTINCT
    ch.id,
    ch.parent_id,
    ch.user_id,
    ch.school_name,
    ch.class_number,
    ch.birth_day,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.phone,
    ui.email,
    g.id as group_id,
    c.name_course
FROM child ch
INNER JOIN user_info ui ON ui.id = ch.user_id
INNER JOIN group_child gc ON gc.child_id = ch.id
INNER JOIN "group" g ON g.id = gc.group_id
INNER JOIN course c ON c.id = g.course_id
INNER JOIN course_teacher ct ON ct.group_id = g.id
INNER JOIN teacher t ON t.id = ct.teacher_id
WHERE current_user = 'teacher_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND t.user_id::text = current_setting('app.current_user_id', true));

-- Представление: расписание и домашнее задание для групп преподавателя
CREATE OR REPLACE VIEW teacher_lessons AS
SELECT 
    l.id,
    l.group_id,
    l.lesson_date,
    l.lesson_topic,
    l.homework,
    l.materials_url,
    l.comment,
    l.study_room_id,
    sr.number_room,
    sr.address as room_address,
    g.day_of_week,
    g.time_set,
    g.group_type,
    c.name_course,
    c.id as course_id
FROM lesson l
INNER JOIN "group" g ON g.id = l.group_id
INNER JOIN course c ON c.id = g.course_id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
INNER JOIN course_teacher ct ON ct.group_id = g.id
INNER JOIN teacher t ON t.id = ct.teacher_id
WHERE current_user = 'teacher_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND t.user_id::text = current_setting('app.current_user_id', true))
ORDER BY l.lesson_date DESC, g.time_set;

-- Представление: группы преподавателя
CREATE OR REPLACE VIEW teacher_groups AS
SELECT DISTINCT
    g.id,
    g.group_type,
    g.course_id,
    g.year,
    g.day_of_week,
    g.time_set,
    g.closure_date,
    c.name_course,
    c.description,
    c.min_class,
    c.max_class,
    c.max_students,
    COUNT(DISTINCT gc.child_id) as current_students_count
FROM "group" g
INNER JOIN course c ON c.id = g.course_id
INNER JOIN course_teacher ct ON ct.group_id = g.id
INNER JOIN teacher t ON t.id = ct.teacher_id
LEFT JOIN group_child gc ON gc.group_id = g.id
WHERE current_user = 'teacher_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND t.user_id::text = current_setting('app.current_user_id', true))
GROUP BY g.id, g.group_type, g.course_id, g.year, g.day_of_week, 
         g.time_set, g.closure_date, c.name_course, c.description, 
         c.min_class, c.max_class, c.max_students;

-- ============================================================================
-- ВЫДАЧА ПРАВ ДОСТУПА ДЛЯ РОДИТЕЛЕЙ
-- ============================================================================

GRANT SELECT ON parent_own_account TO parent_role;
GRANT SELECT ON parent_children TO parent_role;
GRANT SELECT ON parent_groups TO parent_role;
GRANT SELECT ON parent_lessons TO parent_role;
GRANT SELECT ON parent_teacher_contacts TO parent_role;

-- ============================================================================
-- ВЫДАЧА ПРАВ ДОСТУПА ДЛЯ ДЕТЕЙ
-- ============================================================================

GRANT SELECT ON child_own_account TO child_role;
GRANT SELECT ON child_own_group TO child_role;
GRANT SELECT ON child_lessons TO child_role;

-- ============================================================================
-- ВЫДАЧА ПРАВ ДОСТУПА ДЛЯ ПРЕПОДАВАТЕЛЕЙ
-- ============================================================================

GRANT SELECT ON teacher_children TO teacher_role;
GRANT SELECT ON teacher_lessons TO teacher_role;
GRANT SELECT ON teacher_groups TO teacher_role;

-- ============================================================================
-- КОММЕНТАРИИ К ПРЕДСТАВЛЕНИЯМ
-- ============================================================================

COMMENT ON VIEW parent_own_account IS 'Собственный аккаунт родителя';
COMMENT ON VIEW parent_children IS 'Дети родителя';
COMMENT ON VIEW parent_groups IS 'Группы, где учатся дети родителя';
COMMENT ON VIEW parent_lessons IS 'Расписание занятий для групп детей родителя';
COMMENT ON VIEW parent_teacher_contacts IS 'Контакты учителей, ведущих группы детей родителя';

COMMENT ON VIEW child_own_account IS 'Собственный аккаунт ребенка';
COMMENT ON VIEW child_own_group IS 'Группа ребенка';
COMMENT ON VIEW child_lessons IS 'Расписание и домашнее задание для группы ребенка';

COMMENT ON VIEW teacher_children IS 'Дети в группах преподавателя';
COMMENT ON VIEW teacher_lessons IS 'Расписание и домашнее задание для групп преподавателя';
COMMENT ON VIEW teacher_groups IS 'Группы преподавателя с количеством студентов';

-- ============================================================================
-- ПРИМЕРЫ ИСПОЛЬЗОВАНИЯ
-- ============================================================================

/*
-- Пример 1: Создание пользователя-родителя
CREATE USER parent_user WITH PASSWORD 'secure_password';
GRANT parent_role TO parent_user;

-- Пример 2: Создание пользователя-ребенка
CREATE USER child_user WITH PASSWORD 'secure_password';
GRANT child_role TO child_user;

-- Пример 3: Создание пользователя-преподавателя
CREATE USER teacher_user WITH PASSWORD 'secure_password';
GRANT teacher_role TO teacher_user;

-- Пример 4: Использование в приложении
-- Перед выполнением запросов от имени пользователя установить:
SET ROLE parent_role;
SET app.current_user_id = '11111111-1111-1111-1111-111111111111';

-- Затем можно выполнять запросы:
SELECT * FROM parent_children;
SELECT * FROM parent_lessons;
SELECT * FROM parent_teacher_contacts;
*/

-- ============================================================================
-- АЛЬТЕРНАТИВНЫЙ ВАРИАНТ: ФУНКЦИИ С ПАРАМЕТРАМИ
-- ============================================================================
-- Для более удобного использования можно создать функции, которые принимают
-- user_id как параметр. Это упрощает работу в приложении.
-- ============================================================================

-- Функция для получения детей родителя
CREATE OR REPLACE FUNCTION get_parent_children(p_user_id UUID)
RETURNS TABLE (
    child_id UUID,
    parent_id UUID,
    user_id UUID,
    school_name VARCHAR(100),
    class_number INT,
    birth_day DATE,
    name VARCHAR(100),
    surname VARCHAR(100),
    patronymic VARCHAR(100),
    phone VARCHAR(16),
    email VARCHAR(254)
) 
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.id,
        c.parent_id,
        c.user_id,
        c.school_name,
        c.class_number,
        c.birth_day,
        ui.name,
        ui.surname,
        ui.patronymic,
        ui.phone,
        ui.email
    FROM child c
    INNER JOIN parent p ON p.id = c.parent_id
    INNER JOIN user_info ui ON ui.id = c.user_id
    WHERE p.user_id = p_user_id;
END;
$$;

-- Функция для получения расписания родителя
CREATE OR REPLACE FUNCTION get_parent_lessons(p_user_id UUID)
RETURNS TABLE (
    lesson_id UUID,
    group_id UUID,
    lesson_date DATE,
    lesson_topic VARCHAR(200),
    homework TEXT,
    materials_url VARCHAR,
    comment TEXT,
    study_room_id UUID,
    number_room INT,
    room_address VARCHAR(100),
    day_of_week VARCHAR(100),
    time_set VARCHAR(100),
    name_course VARCHAR(100)
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        l.id,
        l.group_id,
        l.lesson_date,
        l.lesson_topic,
        l.homework,
        l.materials_url,
        l.comment,
        l.study_room_id,
        sr.number_room,
        sr.address,
        g.day_of_week,
        g.time_set,
        c.name_course
    FROM lesson l
    INNER JOIN "group" g ON g.id = l.group_id
    INNER JOIN course c ON c.id = g.course_id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    INNER JOIN group_child gc ON gc.group_id = g.id
    INNER JOIN child ch ON ch.id = gc.child_id
    INNER JOIN parent p ON p.id = ch.parent_id
    WHERE p.user_id = p_user_id
    ORDER BY l.lesson_date DESC, g.time_set;
END;
$$;

-- Функция для получения контактов учителей родителя
CREATE OR REPLACE FUNCTION get_parent_teacher_contacts(p_user_id UUID)
RETURNS TABLE (
    teacher_id UUID,
    user_id UUID,
    name VARCHAR(100),
    surname VARCHAR(100),
    patronymic VARCHAR(100),
    phone VARCHAR(16),
    email VARCHAR(254),
    work_experience INT,
    work_place VARCHAR(100),
    teacher_type teacher_type,
    group_id UUID,
    name_course VARCHAR(100)
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        t.id,
        ui.id,
        ui.name,
        ui.surname,
        ui.patronymic,
        ui.phone,
        ui.email,
        t.work_experience,
        t.work_place,
        t.teacher_type,
        g.id,
        c.name_course
    FROM teacher t
    INNER JOIN user_info ui ON ui.id = t.user_id
    INNER JOIN course_teacher ct ON ct.teacher_id = t.id
    INNER JOIN "group" g ON g.id = ct.group_id
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN group_child gc ON gc.group_id = g.id
    INNER JOIN child ch ON ch.id = gc.child_id
    INNER JOIN parent p ON p.id = ch.parent_id
    WHERE p.user_id = p_user_id;
END;
$$;

-- Функция для получения расписания ребенка
CREATE OR REPLACE FUNCTION get_child_lessons(c_user_id UUID)
RETURNS TABLE (
    lesson_id UUID,
    group_id UUID,
    lesson_date DATE,
    lesson_topic VARCHAR(200),
    homework TEXT,
    materials_url VARCHAR,
    comment TEXT,
    study_room_id UUID,
    number_room INT,
    room_address VARCHAR(100),
    day_of_week VARCHAR(100),
    time_set VARCHAR(100),
    name_course VARCHAR(100)
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        l.id,
        l.group_id,
        l.lesson_date,
        l.lesson_topic,
        l.homework,
        l.materials_url,
        l.comment,
        l.study_room_id,
        sr.number_room,
        sr.address,
        g.day_of_week,
        g.time_set,
        c.name_course
    FROM lesson l
    INNER JOIN "group" g ON g.id = l.group_id
    INNER JOIN course c ON c.id = g.course_id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    INNER JOIN group_child gc ON gc.group_id = g.id
    INNER JOIN child ch ON ch.id = gc.child_id
    WHERE ch.user_id = c_user_id
    ORDER BY l.lesson_date DESC, g.time_set;
END;
$$;

-- Функция для получения детей в группах преподавателя
CREATE OR REPLACE FUNCTION get_teacher_children(t_user_id UUID)
RETURNS TABLE (
    child_id UUID,
    parent_id UUID,
    user_id UUID,
    school_name VARCHAR(100),
    class_number INT,
    birth_day DATE,
    name VARCHAR(100),
    surname VARCHAR(100),
    patronymic VARCHAR(100),
    phone VARCHAR(16),
    email VARCHAR(254),
    group_id UUID,
    name_course VARCHAR(100)
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        ch.id,
        ch.parent_id,
        ch.user_id,
        ch.school_name,
        ch.class_number,
        ch.birth_day,
        ui.name,
        ui.surname,
        ui.patronymic,
        ui.phone,
        ui.email,
        g.id,
        c.name_course
    FROM child ch
    INNER JOIN user_info ui ON ui.id = ch.user_id
    INNER JOIN group_child gc ON gc.child_id = ch.id
    INNER JOIN "group" g ON g.id = gc.group_id
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN course_teacher ct ON ct.group_id = g.id
    INNER JOIN teacher t ON t.id = ct.teacher_id
    WHERE t.user_id = t_user_id;
END;
$$;

-- Функция для получения расписания преподавателя
CREATE OR REPLACE FUNCTION get_teacher_lessons(t_user_id UUID)
RETURNS TABLE (
    lesson_id UUID,
    group_id UUID,
    lesson_date DATE,
    lesson_topic VARCHAR(200),
    homework TEXT,
    materials_url VARCHAR,
    comment TEXT,
    study_room_id UUID,
    number_room INT,
    room_address VARCHAR(100),
    day_of_week VARCHAR(100),
    time_set VARCHAR(100),
    group_type group_type,
    name_course VARCHAR(100),
    course_id UUID
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        l.id,
        l.group_id,
        l.lesson_date,
        l.lesson_topic,
        l.homework,
        l.materials_url,
        l.comment,
        l.study_room_id,
        sr.number_room,
        sr.address,
        g.day_of_week,
        g.time_set,
        g.group_type,
        c.name_course,
        c.id
    FROM lesson l
    INNER JOIN "group" g ON g.id = l.group_id
    INNER JOIN course c ON c.id = g.course_id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    INNER JOIN course_teacher ct ON ct.group_id = g.id
    INNER JOIN teacher t ON t.id = ct.teacher_id
    WHERE t.user_id = t_user_id
    ORDER BY l.lesson_date DESC, g.time_set;
END;
$$;

-- Функция для получения групп преподавателя
CREATE OR REPLACE FUNCTION get_teacher_groups(t_user_id UUID)
RETURNS TABLE (
    group_id UUID,
    group_type group_type,
    course_id UUID,
    year DATE,
    day_of_week VARCHAR(100),
    time_set VARCHAR(100),
    closure_date DATE,
    name_course VARCHAR(100),
    description TEXT,
    min_class INT,
    max_class INT,
    max_students INT,
    current_students_count BIGINT
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT
        g.id,
        g.group_type,
        g.course_id,
        g.year,
        g.day_of_week,
        g.time_set,
        g.closure_date,
        c.name_course,
        c.description,
        c.min_class,
        c.max_class,
        c.max_students,
        COUNT(DISTINCT gc.child_id)
    FROM "group" g
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN course_teacher ct ON ct.group_id = g.id
    INNER JOIN teacher t ON t.id = ct.teacher_id
    LEFT JOIN group_child gc ON gc.group_id = g.id
    WHERE t.user_id = t_user_id
    GROUP BY g.id, g.group_type, g.course_id, g.year, g.day_of_week, 
             g.time_set, g.closure_date, c.name_course, c.description, 
             c.min_class, c.max_class, c.max_students;
END;
$$;

-- Выдача прав на функции
GRANT EXECUTE ON FUNCTION get_parent_children(UUID) TO parent_role;
GRANT EXECUTE ON FUNCTION get_parent_lessons(UUID) TO parent_role;
GRANT EXECUTE ON FUNCTION get_parent_teacher_contacts(UUID) TO parent_role;

GRANT EXECUTE ON FUNCTION get_child_lessons(UUID) TO child_role;

GRANT EXECUTE ON FUNCTION get_teacher_children(UUID) TO teacher_role;
GRANT EXECUTE ON FUNCTION get_teacher_lessons(UUID) TO teacher_role;
GRANT EXECUTE ON FUNCTION get_teacher_groups(UUID) TO teacher_role;

-- ============================================================================
-- ВАЖНОЕ ПРИМЕЧАНИЕ
-- ============================================================================
-- Для правильной работы представлений необходимо:
-- 1. Устанавливать роль пользователя: SET ROLE parent_role;
-- 2. Устанавливать ID текущего пользователя: 
--    SET app.current_user_id = 'uuid-пользователя';
-- 
-- АЛЬТЕРНАТИВНО: Используйте функции с параметрами user_id:
-- SELECT * FROM get_parent_children('11111111-1111-1111-1111-111111111111');
-- SELECT * FROM get_child_lessons('22222222-2222-2222-2222-222222222222');
-- SELECT * FROM get_teacher_lessons('44444444-4444-4444-4444-444444444444');
-- 
-- В реальном приложении это должно делаться автоматически при подключении
-- пользователя через механизм аутентификации.
-- ============================================================================

