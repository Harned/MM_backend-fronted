from sqlalchemy import text
from app.extensions import db
from app.common.utils import parse_uuid, validate_patch_fields
from app.modules.users.models import User_info
from .models import Parent

def get_parent_profile(parent_id):
    sql = text("""
        SELECT
          ui.id,
          ui.name,
          ui.surname,
          ui.patronymic,
          ui.username,
          ui.phone,
          ui.email,
          ui.address,
          COUNT(DISTINCT ch.id) AS children_count
        FROM user_info ui
        INNER JOIN parent p ON p.user_id = ui.id
        LEFT JOIN child ch  ON ch.parent_id = p.id
        WHERE p.id = :parent_id
        GROUP BY ui.id, ui.name, ui.surname, ui.patronymic,
                 ui.username, ui.phone, ui.email, ui.address;
        """)
    
    rows = db.session.execute(sql, {"parent_id": parent_id}).mappings().all()
    return [dict(r) for r in rows]
    
def get_parent_child_attendance(parent_id):
    sql = text("""
        SELECT
          ch.id            AS child_id,
          ui_child.surname || ' ' || ui_child.name || ' ' || COALESCE(ui_child.patronymic, '') AS child_full_name,
          ch.class_number,
          l.lesson_date,
          l.lesson_topic,
          c.name_course,
          g.day_of_week,
          g.time_set,
          sr.number_room,
          sr.address       AS room_address,
          a.is_present,
          a.comment        AS attendance_comment,
          CASE
            WHEN a.is_present = true  THEN 'Присутствовал'
            WHEN a.is_present = false THEN 'Отсутствовал'
            ELSE 'Не отмечено'
          END              AS attendance_status
        FROM child ch
        INNER JOIN parent p         ON p.id = ch.parent_id
        INNER JOIN user_info ui_child ON ui_child.id = ch.user_id
        INNER JOIN group_child gc   ON gc.child_id = ch.id
        INNER JOIN "group" g        ON g.id = gc.group_id
        INNER JOIN course c         ON c.id = g.course_id
        INNER JOIN lesson l         ON l.group_id = g.id
        LEFT JOIN attendance a      ON a.lesson_id = l.id
        LEFT JOIN study_room sr     ON sr.id = l.study_room_id
        WHERE p.id = :parent_id
        ORDER BY ch.id, l.lesson_date DESC;""")
    
    rows = db.session.execute(sql, {"parent_id": parent_id}).mappings().all()
    return [dict(r) for r in rows]
    
def get_parent_children(parent_id):
    sql = text("""
        SELECT
          ch.id            AS child_id,
          ui.name,
          ui.surname,
          ui.patronymic,
          ui.phone,
          ui.email,
          ch.school_name,
          ch.class_number,
          ch.birth_day
        FROM child ch
        INNER JOIN parent p    ON p.id = ch.parent_id
        INNER JOIN user_info ui ON ui.id = ch.user_id
        WHERE p.id = :parent_id
        ORDER BY ui.surname, ui.name;
    """)

    rows = db.session.execute(sql, {"parent_id": parent_id}).mappings().all()
    return [dict(r) for r in rows]

# def update_parent(parent_id, data: dict):
#     validate_patch_fields(data, {"user_id"})

#     parent_uuid = parse_uuid(parent_id, "parent_id")
#     parent = db.session.get(Parent, parent_uuid)
#     if not parent:
#         return None

#     if "user_id" in data:
#         user_id = parse_uuid(data.get("user_id"), "user_id")
#         if user_id and not db.session.get(User_info, user_id):
#             raise ValueError("user_id does not reference an existing user")
#         if user_id and Parent.query.filter(Parent.user_id == user_id, Parent.id != parent.id).first():
#             raise ValueError("user_id is already assigned to another parent")
#         parent.user_id = user_id

#     db.session.commit()
#     return parent.to_dict()