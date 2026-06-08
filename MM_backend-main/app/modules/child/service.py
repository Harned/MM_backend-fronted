from sqlalchemy import text
from app.extensions import db
from app.common.utils import parse_date, parse_int, parse_uuid, validate_patch_fields
from app.modules.parent.models import Parent
from app.modules.users.models import User_info
from .models import Child

def get_students_with_info():
    sql = text("""
        SELECT
        c.id AS child_id,
        ui.surname,
        ui.name,
        ui.patronymic,
        g.id AS group_id,
        g.group_type,
        g.day_of_week,
        g.time_set,
        l.lesson_date,
        l.lesson_topic,
        a.is_present,
        a.comment AS attendance_comment
        FROM "child" c
        LEFT JOIN "user_info" ui ON ui.id = c.user_id
        LEFT JOIN "group_child" gc ON gc.child_id = c.id
        LEFT JOIN "group" g ON g.id = gc.group_id
        LEFT JOIN "lesson" l ON l.group_id = g.id
        LEFT JOIN "attendance" a ON a.lesson_id = l.id
        ORDER BY ui.surname, ui.name, l.lesson_date;
    """)

    rows = db.session.execute(sql).mappings().all()
    return [dict(r) for r in rows]

def get_child_profile(child_id):
    sql = text("""
        SELECT 
            ui.id as user_id,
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
            ch.parent_id,
            c.name_course,
            g.day_of_week,
            g.time_set
        FROM user_info ui
        INNER JOIN child ch ON ch.user_id = ui.id
        LEFT JOIN group_child gc ON gc.child_id = ch.id
        LEFT JOIN "group" g ON g.id = gc.group_id
        LEFT JOIN course c ON c.id = g.course_id
        WHERE ch.id = :child_id;
    """)
    row = db.session.execute(sql, {"child_id": child_id}).mappings().first()
    return dict(row) if row else None

def update_child(child_id, data: dict):
    validate_patch_fields(data, {"parent_id", "school_name", "class_number", "birth_day"})

    child_uuid = parse_uuid(child_id, "child_id")
    child = db.session.get(Child, child_uuid)
    if not child:
        return None

    if "parent_id" in data:
        parent_id = parse_uuid(data.get("parent_id"), "parent_id")
        if parent_id and not db.session.get(Parent, parent_id):
            raise ValueError("parent_id does not reference an existing parent")
        child.parent_id = parent_id

    # if "user_id" in data:
    #     user_id = parse_uuid(data.get("user_id"), "user_id")
    #     if user_id and not db.session.get(User_info, user_id):
    #         raise ValueError("user_id does not reference an existing user")
    #     if user_id and Child.query.filter(Child.user_id == user_id, Child.id != child.id).first():
    #         raise ValueError("user_id is already assigned to another child")
    #     child.user_id = user_id

    if "school_name" in data:
        child.school_name = data.get("school_name")

    if "class_number" in data:
        child.class_number = parse_int(data.get("class_number"), "class_number")

    if "birth_day" in data:
        child.birth_day = parse_date(data.get("birth_day"), "birth_day")

    db.session.commit()
    return child.to_dict()