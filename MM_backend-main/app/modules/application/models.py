import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Application(db.Model):
    __tablename__ = 'application'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    child_id = db.Column(UUID(as_uuid=True), nullable=True)
    knowledge_id = db.Column(UUID(as_uuid=True), nullable=True)
    course_id = db.Column(UUID(as_uuid=True), nullable=True)

    is_accept = db.Column(db.Boolean, default=False)


    def to_dict(self):
        return {
            "id": str(self.id),
            "child_id": str(self.child_id),
            "knowledge_id": str(self.knowledge_id),
            "course_id": str(self.course_id),
            "is_accept": self.is_accept
        }