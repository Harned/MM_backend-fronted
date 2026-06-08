import uuid
from sqlalchemy.dialects.postgresql import UUID, ENUM
from app.extensions import db

USER_TYPES = ("parent", "child", "teacher", "admin", "methodist")

class User_info(db.Model):
    __tablename__ = 'user_info'

    id = db.Column(
        UUID(as_uuid=True), 
        primary_key=True,
        default=uuid.uuid4)
    
    application_id = db.Column(UUID(as_uuid=True), nullable=True)
    
    name = db.Column(db.String(100), nullable=True)
    surname = db.Column(db.String(100), nullable=True)
    patronymic = db.Column(db.String(100), nullable=True)

    username = db.Column(db.String(100), nullable=True, unique=True)
    password = db.Column(db.String(200), nullable=True)

    phone = db.Column(db.String(16), nullable=True)
    email = db.Column(db.String(254), nullable=True, unique=True)

    address = db.Column(db.Text, nullable=True)
    
    temp_password = db.Column(db.Boolean, default=True)
    is_active = db.Column(db.Boolean, default=False)

    user_type = db.Column("user_type", ENUM(*USER_TYPES, name="user_type_enum"), nullable=True)

    avatar_url = db.Column(db.String(500), nullable=True, default='/avatars/default.png')

    def to_dict(self):
        return {
            "id": str(self.id),
            "application_id": str(self.application_id) if self.application_id else None,
            "name": self.name,
            "surname": self.surname,
            "patronymic": self.patronymic,
            "username": self.username,
            "phone": self.phone,
            "email": self.email,
            "address": self.address,
            "temp_password": self.temp_password,
            "is_active": self.is_active,
            "user_type": self.user_type,
            "avatar_url": self.avatar_url
        }