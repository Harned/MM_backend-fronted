import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Lesson(db.Model):
    __tablename__ = 'lesson'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    group_id = db.Column(UUID(as_uuid=True), nullable=True)
    study_room_id = db.Column(UUID(as_uuid=True), nullable=True)

    lesson_date = db.Column(db.DateTime, nullable=True)
    lesson_topic = db.Column(db.String(200), nullable=True)
    homework = db.Column(db.Text, nullable=True)
    materials_url = db.Column(db.Text, nullable=True)
    comment = db.Column(db.Text, nullable=True)


    def to_dict(self):
        return {
            "id": str(self.id),
            "group_id": str(self.group_id),
            "study_room_id": str(self.study_room_id),
            "lesson_date": self.lesson_date.isoformat() if self.lesson_date else None,
            "lesson_topic": self.lesson_topic,
            "homework": self.homework,
            "materials_url": self.materials_url,
            "comment": self.comment
        }