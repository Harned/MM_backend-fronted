import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Course_Teacher(db.Model):
    __tablename__ = 'course_teacher'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    course_id = db.Column(UUID(as_uuid=True), nullable=True)
    teacher_id = db.Column(UUID(as_uuid=True), nullable=True)


    def to_dict(self):
        return {
            "id": str(self.id),
            "course_id": str(self.course_id),
            "teacher_id": str(self.teacher_id)
        }