import uuid
from sqlalchemy.dialects.postgresql import UUID
from app.extensions import db

class Study_Room(db.Model):
    __tablename__ = 'study_room'

    id = db.Column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4)

    number_room = db.Column(db.Integer, nullable=True)
    is_multimedia = db.Column(db.Boolean, nullable=True)
    max_students = db.Column(db.Integer, nullable=True)
    count_PC = db.Column(db.Integer, nullable=True)
    address = db.Column(db.String(100), nullable=True)


    def to_dict(self):
        return {
            "id": str(self.id),
            "number_room": self.number_room,
            "is_multimedia": self.is_multimedia,
            "max_students": self.max_students,
            "count_PC": self.count_PC,
            "address": self.address
        }