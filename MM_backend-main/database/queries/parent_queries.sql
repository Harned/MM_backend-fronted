-- ============================================================================
-- ЗАПРОСЫ ДЛЯ РОДИТЕЛЯ
-- ============================================================================
-- Использование: SET ROLE parent_role; SET app.current_user_id = 'user_id';
-- ============================================================================

-- ============================================================================
-- ЗАПРОС 1: ПРОСМОТР ЖУРНАЛА РЕБЕНКА (ПОСЕЩАЕМОСТЬ)
-- ============================================================================
-- Родитель видит посещаемость всех своих детей
-- ============================================================================

CREATE OR REPLACE VIEW parent_child_attendance AS
SELECT 
    ch.id as child_id,
    ui_child.surname || ' ' || ui_child.name || ' ' || COALESCE(ui_child.patronymic, '') as child_full_name,
    ui_child.class_number,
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
INNER JOIN parent p ON p.id = ch.parent_id
INNER JOIN user_info ui_child ON ui_child.id = ch.user_id
INNER JOIN group_child gc ON gc.child_id = ch.id
INNER JOIN "group" g ON g.id = gc.group_id
INNER JOIN course c ON c.id = g.course_id
INNER JOIN lesson l ON l.group_id = g.id
LEFT JOIN attendance a ON a.lesson_id = l.id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND p.user_id::text = current_setting('app.current_user_id', true))
ORDER BY ch.id, l.lesson_date DESC;

-- Функция для получения журнала ребенка родителем
CREATE OR REPLACE FUNCTION get_parent_child_attendance(p_user_id UUID, p_child_id UUID DEFAULT NULL)
RETURNS TABLE (
    child_id UUID,
    child_full_name TEXT,
    class_number INT,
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
        ch.id,
        ui_child.surname || ' ' || ui_child.name || ' ' || COALESCE(ui_child.patronymic, '') as child_full_name,
        ch.class_number,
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
    INNER JOIN parent p ON p.id = ch.parent_id
    INNER JOIN user_info ui_child ON ui_child.id = ch.user_id
    INNER JOIN group_child gc ON gc.child_id = ch.id
    INNER JOIN "group" g ON g.id = gc.group_id
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN lesson l ON l.group_id = g.id
    LEFT JOIN attendance a ON a.lesson_id = l.id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    WHERE p.user_id = p_user_id
      AND (p_child_id IS NULL OR ch.id = p_child_id)
    ORDER BY ch.id, l.lesson_date DESC;
END;
$$;

-- ============================================================================
-- ЗАПРОС 2: ПРОСМОТР РАСПИСАНИЯ РЕБЕНКА
-- ============================================================================
-- Родитель видит расписание занятий для всех своих детей
-- ============================================================================

CREATE OR REPLACE VIEW parent_child_schedule AS
SELECT 
    ch.id as child_id,
    ui_child.surname || ' ' || ui_child.name || ' ' || COALESCE(ui_child.patronymic, '') as child_full_name,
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
INNER JOIN parent p ON p.id = ch.parent_id
INNER JOIN user_info ui_child ON ui_child.id = ch.user_id
INNER JOIN group_child gc ON gc.child_id = ch.id
INNER JOIN "group" g ON g.id = gc.group_id
INNER JOIN course c ON c.id = g.course_id
INNER JOIN lesson l ON l.group_id = g.id
LEFT JOIN study_room sr ON sr.id = l.study_room_id
LEFT JOIN course_teacher ct ON ct.group_id = g.id
LEFT JOIN teacher t ON t.id = ct.teacher_id
LEFT JOIN user_info ui_teacher ON ui_teacher.id = t.user_id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND p.user_id::text = current_setting('app.current_user_id', true))
ORDER BY ch.id, l.lesson_date DESC, g.time_set;

-- Функция для получения расписания ребенка родителем
CREATE OR REPLACE FUNCTION get_parent_child_schedule(p_user_id UUID, p_child_id UUID DEFAULT NULL)
RETURNS TABLE (
    child_id UUID,
    child_full_name TEXT,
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
        ch.id,
        ui_child.surname || ' ' || ui_child.name || ' ' || COALESCE(ui_child.patronymic, '') as child_full_name,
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
    INNER JOIN parent p ON p.id = ch.parent_id
    INNER JOIN user_info ui_child ON ui_child.id = ch.user_id
    INNER JOIN group_child gc ON gc.child_id = ch.id
    INNER JOIN "group" g ON g.id = gc.group_id
    INNER JOIN course c ON c.id = g.course_id
    INNER JOIN lesson l ON l.group_id = g.id
    LEFT JOIN study_room sr ON sr.id = l.study_room_id
    LEFT JOIN course_teacher ct ON ct.group_id = g.id
    LEFT JOIN teacher t ON t.id = ct.teacher_id
    LEFT JOIN user_info ui_teacher ON ui_teacher.id = t.user_id
    WHERE p.user_id = p_user_id
      AND (p_child_id IS NULL OR ch.id = p_child_id)
    ORDER BY ch.id, l.lesson_date DESC, g.time_set;
END;
$$;

-- ============================================================================
-- ЗАПРОС 3: ПРОСМОТР СВОЕГО ПРОФИЛЯ РОДИТЕЛЕМ
-- ============================================================================
-- Родитель видит свой профиль
-- ============================================================================

CREATE OR REPLACE VIEW parent_own_profile AS
SELECT 
    ui.id,
    ui.name,
    ui.surname,
    ui.patronymic,
    ui.username,
    ui.phone,
    ui.email,
    ui.address,
    COUNT(DISTINCT ch.id) as children_count
FROM user_info ui
INNER JOIN parent p ON p.user_id = ui.id
LEFT JOIN child ch ON ch.parent_id = p.id
WHERE current_user = 'parent_role' OR
      (current_setting('app.current_user_id', true) IS NOT NULL
       AND ui.id::text = current_setting('app.current_user_id', true))
GROUP BY ui.id, ui.name, ui.surname, ui.patronymic, ui.username, ui.phone, ui.email, ui.address;

-- Функция для получения профиля родителя
CREATE OR REPLACE FUNCTION get_parent_profile(p_user_id UUID)
RETURNS TABLE (
    id UUID,
    name VARCHAR(100),
    surname VARCHAR(100),
    patronymic VARCHAR(100),
    username VARCHAR(100),
    phone VARCHAR(16),
    email VARCHAR(254),
    address VARCHAR,
    children_count BIGINT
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
        COUNT(DISTINCT ch.id)
    FROM user_info ui
    INNER JOIN parent p ON p.user_id = ui.id
    LEFT JOIN child ch ON ch.parent_id = p.id
    WHERE ui.id = p_user_id
    GROUP BY ui.id, ui.name, ui.surname, ui.patronymic, ui.username, ui.phone, ui.email, ui.address;
END;
$$;

-- ============================================================================
-- ВЫДАЧА ПРАВ ДОСТУПА
-- ============================================================================

GRANT SELECT ON parent_child_attendance TO parent_role;
GRANT SELECT ON parent_child_schedule TO parent_role;
GRANT SELECT ON parent_own_profile TO parent_role;

GRANT EXECUTE ON FUNCTION get_parent_child_attendance(UUID, UUID) TO parent_role;
GRANT EXECUTE ON FUNCTION get_parent_child_schedule(UUID, UUID) TO parent_role;
GRANT EXECUTE ON FUNCTION get_parent_profile(UUID) TO parent_role;

-- ============================================================================
-- КОММЕНТАРИИ
-- ============================================================================

COMMENT ON VIEW parent_child_attendance IS 'Журнал посещаемости детей родителя';
COMMENT ON VIEW parent_child_schedule IS 'Расписание занятий детей родителя';
COMMENT ON VIEW parent_own_profile IS 'Профиль родителя';

COMMENT ON FUNCTION get_parent_child_attendance IS 'Получить журнал посещаемости ребенка родителем';
COMMENT ON FUNCTION get_parent_child_schedule IS 'Получить расписание ребенка родителем';
COMMENT ON FUNCTION get_parent_profile IS 'Получить профиль родителя';


