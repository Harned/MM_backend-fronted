import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Group_Child(db.Model):
    __tablename__ = 'group_child'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    group_id = db.Column(UUID(as_uuid=True), nullable=True)
    child_id = db.Column(UUID(as_uuid=True), nullable=True)
    application_date = db.Column(db.DateTime, nullable=True)


    def to_dict(self):
        return {
            "id": str(self.id),
            "group_id": str(self.group_id),
            "child_id": str(self.child_id),
            "application_date": self.application_date.isoformat() if self.application_date else None
        }