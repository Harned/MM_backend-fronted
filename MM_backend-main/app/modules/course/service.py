from sqlalchemy import text
from app.extensions import db

def get_courses():
    sql = text("""
        SELECT
        c.id,
        c.name_course,
        c.min_class,
        c.max_class,
        c.max_students,
        c.description
        FROM "course" c
        ORDER BY c.name_course;
    """)

    rows = db.session.execute(sql).mappings().all()
    return [dict(r) for r in rows]

def get_course(course_id):
    sql = text("""
        SELECT
        c.id,
        c.name_course,
        c.min_class,
        c.max_class,
        c.max_students,
        c.description
        FROM "course" c
        WHERE c.id = :course_id;

    """)

    rows = db.session.execute(sql, {"course_id": course_id}).mappings().all()
    return [dict(r) for r in rows]
