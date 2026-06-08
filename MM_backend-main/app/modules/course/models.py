import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Course(db.Model):
    __tablename__ = 'course'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    name_course = db.Column(db.String(100), nullable=True)
    min_class = db.Column(db.Integer, nullable=True)
    max_class = db.Column(db.Integer, nullable=True)
    max_students = db.Column(db.Integer, nullable=True)

    description = db.Column(db.Text, nullable=True)


    def to_dict(self):
        return {
            "id": str(self.id),
            "name_course": self.name_course,
            "min_class": self.min_class,
            "max_class": self.max_class,
            "max_students": self.max_students,
            "description": self.description
        }