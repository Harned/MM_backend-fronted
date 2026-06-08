import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Child_Knowledge(db.Model):
    __tablename__ = 'child_knowledge'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    child_id = db.Column(UUID(as_uuid=True), nullable=True)

    knowledge = db.Column(db.Text, nullable=True)

    def to_dict(self):
        return {
            "id": str(self.id),
            "child_id": str(self.child_id),
            "knowledge": self.knowledge,

        }