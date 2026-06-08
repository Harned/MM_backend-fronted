import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Attendance(db.Model):
    __tablename__ = 'attendance'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    lesson_id = db.Column(UUID(as_uuid=True), nullable=True)

    is_present = db.Column(db.Boolean, nullable=True)
    comment = db.Column(db.Text, nullable=True)


    def to_dict(self):
        return {
            "id": str(self.id),
            "lesson_id": str(self.lesson_id),
            "is_present": self.is_present,
            "comment": self.comment
        }