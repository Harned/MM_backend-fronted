import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Child(db.Model):
    __tablename__ = 'child'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    parent_id = db.Column(UUID(as_uuid=True), nullable=True)
    user_id = db.Column(UUID(as_uuid=True), nullable=True)

    school_name = db.Column(db.String(100), nullable=True)
    class_number = db.Column(db.Integer, nullable=True)
    birth_day = db.Column(db.DateTime, nullable=True)

    def to_dict(self):
        return {
            "id": str(self.id),
            "parent_id": str(self.parent_id),
            "user_id": str(self.user_id),
            "school_name": self.school_name,
            "class_number": self.class_number,
            "birth_day": self.birth_day.isoformat() if self.birth_day else None
        }