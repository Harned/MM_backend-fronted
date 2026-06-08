from sqlalchemy import text
from app.extensions import db
from app.common.utils import parse_int, parse_uuid, validate_patch_fields
from app.modules.users.models import User_info
from .models import Teacher, TypeTeach

def get_teacher_groups(teacher_id):
    sql = text("""
        SELECT
          g.id AS group_id,
          g.group_type,
          c.name_course,
          g.day_of_week,
          g.time_set,
          COUNT(gc.child_id) AS student_count
        FROM teacher t
        INNER JOIN course_teacher ct ON ct.teacher_id = t.id
        INNER JOIN "group" g         ON g.id = ct.group_id
        INNER JOIN course c          ON c.id = g.course_id
        LEFT JOIN group_child gc     ON gc.group_id = g.id
        WHERE t.id = :teacher_id
        GROUP BY g.id, g.group_type, c.name_course, g.day_of_week, g.time_set
        ORDER BY c.name_course, g.day_of_week, g.time_set;
    """)

    rows = db.session.execute(sql, {"teacher_id": teacher_id}).mappings().all()
    return [dict(r) for r in rows]

def get_teacher_lessons(teacher_id):
    sql = text("""
        SELECT
          l.lesson_date,
          l.lesson_topic,
          g.id AS group_id,
          g.group_type,
          g.day_of_week,
          g.time_set,
          c.name_course,
          sr.number_room,
          sr.address AS room_address
        FROM teacher t
        INNER JOIN course_teacher ct ON ct.teacher_id = t.id
        INNER JOIN "group" g         ON g.id = ct.group_id
        INNER JOIN course c          ON c.id = g.course_id
        INNER JOIN lesson l          ON l.group_id = g.id
        LEFT JOIN study_room sr      ON sr.id = l.study_room_id
        WHERE t.id = :teacher_id
        ORDER BY l.lesson_date DESC, g.time_set;
    """)

    rows = db.session.execute(sql, {"teacher_id": teacher_id}).mappings().all()
    return [dict(r) for r in rows]

def get_teacher_children(teacher_id):
    sql = text("""
        SELECT DISTINCT
          ch.id AS child_id,
          ch.parent_id,
          ch.user_id,
          ch.school_name,
          ch.class_number,
          ch.birth_day,
          ui_ch.name,
          ui_ch.surname,
          ui_ch.patronymic,
          ui_ch.phone,
          ui_ch.email,
          g.id AS group_id,
          c.name_course
        FROM child ch
        INNER JOIN user_info ui_ch    ON ui_ch.id = ch.user_id
        INNER JOIN group_child gc     ON gc.child_id = ch.id
        INNER JOIN "group" g          ON g.id = gc.group_id
        INNER JOIN course c           ON c.id = g.course_id
        INNER JOIN course_teacher ct  ON ct.group_id = g.id
        INNER JOIN teacher t          ON t.id = ct.teacher_id
        WHERE t.id = :teacher_id
        ORDER BY ui_ch.surname, ui_ch.name, c.name_course;
    """)

    rows = db.session.execute(sql, {"teacher_id": teacher_id}).mappings().all()
    return [dict(r) for r in rows]

def _parse_teacher_type(value):
    if value is None:
        return None
    if isinstance(value, TypeTeach):
        return value
    
    normalized_value = str(value).strip().lower()
    try:
        return TypeTeach(normalized_value)
    except ValueError as exc:
        raise ValueError("teacher_type must be one of: main, assistant") from exc
    
def update_teacher(teacher_id, data: dict):
    validate_patch_fields(data, {"user_id", "work_experience", "work_place", "teacher_type"})

    teacher_uuid = parse_uuid(teacher_id, "teacher_id")
    teacher = db.session.get(Teacher, teacher_uuid)
    if not teacher:
        return None

    if "user_id" in data:
        user_id = parse_uuid(data.get("user_id"), "user_id")
        if user_id and not db.session.get(User_info, user_id):
            raise ValueError("user_id does not reference an existing user")
        if user_id and Teacher.query.filter(Teacher.user_id == user_id, Teacher.id != teacher.id).first():
            raise ValueError("user_id is already assigned to another teacher")
        teacher.user_id = user_id

    if "work_experience" in data:
        teacher.work_experience = parse_int(data.get("work_experience"), "work_experience")

    if "work_place" in data:
        teacher.work_place = data.get("work_place")

    if "teacher_type" in data:
        teacher.teacher_type = _parse_teacher_type(data.get("teacher_type"))

    db.session.commit()
    return teacher.to_dict()