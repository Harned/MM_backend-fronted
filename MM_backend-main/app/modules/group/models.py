import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db
from enum import Enum

class TypeGroup(Enum):
    Base = "base"
    Reserve = "Reserve"

class Group(db.Model):
    __tablename__ = 'group'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    course_id = db.Column(UUID(as_uuid=True), nullable=True)

    group_type = db.Column(db.Enum(TypeGroup), nullable=True)
    year = db.Column(db.DateTime, nullable=True)
    day_of_week = db.Column(db.String(100), nullable=True)
    time_set = db.Column(db.String(100), nullable=True)
    closure_date = db.Column(db.DateTime, nullable=True)

    def to_dict(self):
        return {
            "id": str(self.id),
            "course_id": str(self.course_id),
            "group_type": self.min_class.value,
            "year": self.year.isoformat() if self.year else None,
            "day_of_week": self.day_of_week,
            "time_set": self.time_set,
            "closure_date": self.closure_date.isoformat() if self.closure_date else None
        }