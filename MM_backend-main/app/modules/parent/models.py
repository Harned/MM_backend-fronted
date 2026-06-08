import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Parent(db.Model):
    __tablename__ = 'parent'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    user_id = db.Column(UUID(as_uuid=True), nullable=True)

    def to_dict(self):
        return {
            "id": str(self.id),
            "user_id": str(self.user_id)
        }