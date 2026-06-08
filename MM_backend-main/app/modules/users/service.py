import uuid
from typing import Optional
from .models import User_info
from app.extensions import db

def get_all_users():
    return [u.to_dict() for u in User_info.query.all()]

def get_user(username: str) -> Optional[User_info]:
    return User_info.query.filter_by(username = username).first()

def create_user(data: dict):
    user = User_info(
        application_id=data.get("application_id"),
        name=data.get("name"),
        surname=data.get("surname"),
        patronymic=data.get("patronymic"),
        username=data.get("username"),
        password=data.get("password"),
        phone=data.get("phone"),
        email=data.get("email"),
        address=data.get("address"),
        temp_password=data.get("temp_password", True),
        user_type=data.get("user_type"),
        avatar_url=data.get("avatar_url") or '/avatars/default.png'
    )

    db.session.add(user)
    db.session.commit()

    return user.to_dict()
