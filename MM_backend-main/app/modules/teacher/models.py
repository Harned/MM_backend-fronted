import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db
from enum import Enum

class TypeTeach(Enum):
    main = "main"
    assistant = "assistant"

class Teacher(db.Model):
    __tablename__ = 'teacher'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    user_id = db.Column(UUID(as_uuid=True), nullable=True)
    work_experience = db.Column(db.Integer, nullable=True)

    work_place = db.Column(db.String(100), nullable=True)

    teacher_type = db.Column(db.Enum(TypeTeach), nullable=True)

    def to_dict(self):
        return {
            "id": str(self.id),
            "user_id": str(self.user_id),
            "work_experience": self.work_experience,
            "work_place": self.work_place,
            "teacher_type": self.teacher_type.value
        }
