-- ============================================================================
-- ЗАПРОСЫ ДЛЯ РЕБЕНКА
-- ============================================================================
-- Использование: SET ROLE child_role; SET app.current_user_id = 'user_id';
-- ============================================================================

-- ============================================================================
-- ЗАПРОС 1: ПРОСМОТР СВОЕГО ЖУРНАЛА (ПОСЕЩАЕМОСТЬ)
-- ============================================================================
-- Ребенок видит свою посещаемость
-- ============================================================================

CREATE OR REPLACE VIEW child_own_attendance AS
SELECT 
    l.lesson_date,
    l.lesson_topic,
    c.name_course,
    g.day_of_week,
    g.time_set,
    sr.number_room,
    sr.address as room_address,
    a.is_present,
    a.comment as attendance_comment,
    CASE 
        WHEN a.is_present = true THEN 'Присутствовал'
        WHEN a.is_present = false THEN 'Отсутствовал'
        ELSE 'Не отмечено'
    END as attendance_status
FROM child ch
INNER JOIN user_info ui ON ui.id = ch.user_id
INNER JOIN group_child gc ON gc.child_id = ch.id
INNER JOIN "group" g ON g.id = gc.group_id
INNER JOIN course c ON c.id = g.course_id
INNER JOIN lesson l ON l.group_id = g.id
LEFT JOIN attendance a ON a.lesson_id = l.id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
WHERE (current_user = 'child_role' OR
       (current_setting('app.current_user_id', true) IS NOT NULL
        AND ch.user_id::text = current_setting('app.current_user_id', true)))
  AND gc.child_id = ch.id
ORDER BY l.lesson_date DESC;

-- Функция для получения журнала ребенка
CREATE OR REPLACE FUNCTION get_child_own_attendance(c_user_id UUID)
RETURNS TABLE (
    lesson_date DATE,
    lesson_topic VARCHAR(200),
    name_course VARCHAR(100),
    day_of_week VARCHAR(100),
    time_set VARCHAR(100),
    number_room INT,
    room_address VARCHAR(100),
    is_present BOOLEAN,
    attendance_comment TEXT,
    attendance_status TEXT
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        l.lesson_date,
        l.lesson_topic,
        c.name_course,
        g.day_of_week,
        g.time_set,
        sr.number_room,
        sr.address,
        a.is_present,
        a.comment,
        CASE 
            WHEN a.is_present = true THEN 'Присутствовал'
            WHEN a.is_present = false THEN 'Отсутствовал'
            ELSE 'Не отмечено'
        END
    FROM child ch
    INNER JOIN user_info ui ON ui.id = ch.user_id
    INNER JOIN group_child gc ON gc.child_id = ch.id
    INNER JOIN "group" g ON g.id = gc.group_id
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN lesson l ON l.group_id = g.id
    LEFT JOIN attendance a ON a.lesson_id = l.id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    WHERE ch.user_id = c_user_id
      AND gc.child_id = ch.id
    ORDER BY l.lesson_date DESC;
END;
$$;

-- ============================================================================
-- ЗАПРОС 2: ПРОСМОТР РАСПИСАНИЯ
-- ============================================================================
-- Ребенок видит свое расписание занятий
-- ============================================================================

CREATE OR REPLACE VIEW child_own_schedule AS
SELECT 
    l.id as lesson_id,
    l.lesson_date,
    l.lesson_topic,
    l.homework,
    l.materials_url,
    l.comment as lesson_comment,
    c.name_course,
    g.day_of_week,
    g.time_set,
    sr.number_room,
    sr.address as room_address,
    ui_teacher.surname || ' ' || ui_teacher.name || ' ' || COALESCE(ui_teacher.patronymic, '') as teacher_full_name,
    ui_teacher.phone as teacher_phone,
    ui_teacher.email as teacher_email
FROM child ch
INNER JOIN user_info ui ON ui.id = ch.user_id
INNER JOIN group_child gc ON gc.child_id = ch.id
INNER JOIN "group" g ON g.id = gc.group_id
INNER JOIN course c ON c.id = g.course_id
INNER JOIN lesson l ON l.group_id = g.id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
LEFT JOIN course_teacher ct ON ct.group_id = g.id
LEFT JOIN teacher t ON t.id = ct.teacher_id
LEFT JOIN user_info ui_teacher ON ui_teacher.id = t.user_id
WHERE (current_user = 'child_role' OR
       (current_setting('app.current_user_id', true) IS NOT NULL
        AND ch.user_id::text = current_setting('app.current_user_id', true)))
  AND gc.child_id = ch.id
ORDER BY l.lesson_date DESC, g.time_set;

-- Функция для получения расписания ребенка
CREATE OR REPLACE FUNCTION get_child_own_schedule(c_user_id UUID)
RETURNS TABLE (
    lesson_id UUID,
    lesson_date DATE,
    lesson_topic VARCHAR(200),
    homework TEXT,
    materials_url VARCHAR,
    lesson_comment TEXT,
    name_course VARCHAR(100),
    day_of_week VARCHAR(100),
    time_set VARCHAR(100),
    number_room INT,
    room_address VARCHAR(100),
    teacher_full_name TEXT,
    teacher_phone VARCHAR(16),
    teacher_email VARCHAR(254)
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        l.id,
        l.lesson_date,
        l.lesson_topic,
        l.homework,
        l.materials_url,
        l.comment,
        c.name_course,
        g.day_of_week,
        g.time_set,
        sr.number_room,
        sr.address,
        ui_teacher.surname || ' ' || ui_teacher.name || ' ' || COALESCE(ui_teacher.patronymic, '') as teacher_full_name,
        ui_teacher.phone,
        ui_teacher.email
    FROM child ch
    INNER JOIN user_info ui ON ui.id = ch.user_id
    INNER JOIN group_child gc ON gc.child_id = ch.id
    INNER JOIN "group" g ON g.id = gc.group_id
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN lesson l ON l.group_id = g.id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    LEFT JOIN course_teacher ct ON ct.group_id = g.id
    LEFT JOIN teacher t ON t.id = ct.teacher_id
    LEFT JOIN user_info ui_teacher ON ui_teacher.id = t.user_id
    WHERE ch.user_id = c_user_id
      AND gc.child_id = ch.id
    ORDER BY l.lesson_date DESC, g.time_set;
END;
$$;

-- ============================================================================
-- ЗАПРОС 3: ПРОСМОТР СВОЕГО ПРОФИЛЯ
-- ============================================================================
-- Ребенок видит свой профиль
-- ============================================================================

CREATE OR REPLACE VIEW child_own_profile AS
SELECT 
    ui.id,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.username,
    ui.phone,
    ui.email,
    ui.address,
    ch.school_name,
    ch.class_number,
    ch.birth_day,
    c.name_course as current_course,
    g.day_of_week,
    g.time_set
FROM user_info ui
INNER JOIN child ch ON ch.user_id = ui.id
LEFT JOIN group_child gc ON gc.child_id = ch.id
LEFT JOIN "group" g ON g.id = gc.group_id
LEFT JOIN course c ON c.id = g.course_id
WHERE (current_user = 'child_role' OR
       (current_setting('app.current_user_id', true) IS NOT NULL
        AND ch.user_id::text = current_setting('app.current_user_id', true)));

-- Функция для получения профиля ребенка
CREATE OR REPLACE FUNCTION get_child_own_profile(c_user_id UUID)
RETURNS TABLE (
    id UUID,
    name VARCHAR(100),
    surname VARCHAR(100),
    patronymic VARCHAR(100),
    username VARCHAR(100),
    phone VARCHAR(16),
    email VARCHAR(254),
    address VARCHAR,
    school_name VARCHAR(100),
    class_number INT,
    birth_day DATE,
    current_course VARCHAR(100),
    day_of_week VARCHAR(100),
    time_set VARCHAR(100)
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        ui.id,
        ui.name,
        ui.surname,
        ui.patronymic,
        ui.username,
        ui.phone,
        ui.email,
        ui.address,
        ch.school_name,
        ch.class_number,
        ch.birth_day,
        c.name_course,
        g.day_of_week,
        g.time_set
    FROM user_info ui
    INNER JOIN child ch ON ch.user_id = ui.id
    LEFT JOIN group_child gc ON gc.child_id = ch.id
    LEFT JOIN "group" g ON g.id = gc.group_id
    LEFT JOIN course c ON c.id = g.course_id
    WHERE ch.user_id = c_user_id;
END;
$$;

-- ============================================================================
-- ВЫДАЧА ПРАВ ДОСТУПА
-- ============================================================================

GRANT SELECT ON child_own_attendance TO child_role;
GRANT SELECT ON child_own_schedule TO child_role;
GRANT SELECT ON child_own_profile TO child_role;

GRANT EXECUTE ON FUNCTION get_child_own_attendance(UUID) TO child_role;
GRANT EXECUTE ON FUNCTION get_child_own_schedule(UUID) TO child_role;
GRANT EXECUTE ON FUNCTION get_child_own_profile(UUID) TO child_role;

-- ============================================================================
-- КОММЕНТАРИИ
-- ============================================================================

COMMENT ON VIEW child_own_attendance IS 'Журнал посещаемости ребенка';
COMMENT ON VIEW child_own_schedule IS 'Расписание занятий ребенка';
COMMENT ON VIEW child_own_profile IS 'Профиль ребенка';

COMMENT ON FUNCTION get_child_own_attendance IS 'Получить журнал посещаемости ребенка';
COMMENT ON FUNCTION get_child_own_schedule IS 'Получить расписание ребенка';
COMMENT ON FUNCTION get_child_own_profile IS 'Получить профиль ребенка';


