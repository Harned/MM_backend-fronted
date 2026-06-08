from flask import Blueprint, request, jsonify
from app.common.decorators import role_required
from app.common.utils import parse_date, parse_int, parse_uuid
from app.modules.child.models import Child
from app.modules.parent.models import Parent
from app.modules.teacher.models import Teacher, TypeTeach
from app.modules.security.security import hash_password, password_needs_rehash, verify_password
from app.extensions import db
from flask_jwt_extended import create_access_token, create_refresh_token, jwt_required, get_jwt_identity
from sqlalchemy.exc import IntegrityError
from app.modules.users.models import USER_TYPES, User_info as User

bp = Blueprint("auth", __name__)

def _parse_teacher_type(value):
    if value is None:
        raise ValueError("teacher_type is required for teacher users")
    try:
        return TypeTeach(str(value).strip().lower())
    except ValueError as exc:
        raise ValueError("teacher_type must be one of: main, assistant") from exc


def _build_role_model(user_id, user_type: str, data: dict):
    if user_type == "parent":
        return Parent(user_id=user_id)

    if user_type == "child":
        parent_id = parse_uuid(data.get("parent_id"), "parent_id")
        if not parent_id:
            raise ValueError("parent_id is required for child users")
        if not db.session.get(Parent, parent_id):
            raise ValueError("parent_id does not reference an existing parent")

        return Child(
            parent_id=parent_id,
            user_id=user_id,
            school_name=data.get("school_name"),
            class_number=parse_int(data.get("class_number"), "class_number"),
            birth_day=parse_date(data.get("birth_day"), "birth_day"),
        )

    if user_type == "teacher":
        work_experience = parse_int(data.get("work_experience"), "work_experience")
        if work_experience is None:
            raise ValueError("work_experience is required for teacher users")

        work_place = data.get("work_place")
        if not work_place:
            raise ValueError("work_place is required for teacher users")

        return Teacher(
            user_id=user_id,
            work_experience=work_experience,
            work_place=work_place,
            teacher_type=_parse_teacher_type(data.get("teacher_type")),
        )

    return None

@bp.post("/register")
@jwt_required()
@role_required("admin")
def register():
    """
    ---
    post:
      summary: Создаёт нового пользователя
      requestBody:
        required: true
        content:
          application/json:
            schema: RegisterRequest
      responses:
        '200':
          description: Пользователь создан
          content:
            application/json:
              schema: UserCreatedResponse
        '400':
          description: Ошибка при вызове запроса
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Auth
    """
    data = request.get_json() or {}

    username = data.get("username")
    password = data.get("password")
    user_type = str(data.get("user_type", "")).strip().lower()

    if not username:
        return {"msg": "Username is required"}, 400
    if not password:
        return {"msg": "Password is required"}, 400
    if user_type not in USER_TYPES:
        return {"msg": "user_type must be one of: parent, child, teacher, admin, methodist"}, 400

    username = username.lower()
    email = data.get("email")

    if User.query.filter_by(username=username).first():
        return {"msg": "Username exists"}, 400
    
    if email and User.query.filter_by(email=email).first():
        return {"msg": "Email exists"}, 400

    try:
        user = User(
            username=username,
            password=hash_password(password),
            name=data.get("name"),
            surname=data.get("surname"),
            patronymic=data.get("patronymic"),
            phone=data.get("phone"),
            email=email,
            address=data.get("address"),
            temp_password=True,
            is_active=True,
            application_id=parse_uuid(data.get("application_id"), "application_id"),
            user_type=user_type,
            avatar_url=data.get("avatar_url") or '/avatars/default.png',
        )
        db.session.add(user)
        db.session.flush()

        role_model = _build_role_model(user.id, user_type, data)
        if role_model:
            db.session.add(role_model)

        db.session.commit()
    except ValueError as exc:
        db.session.rollback()
        return {"msg": str(exc)}, 400
    except IntegrityError:
        db.session.rollback()
        return {"msg": "Database constraint error"}, 400

    return {"msg": "User created", "user_id": str(user.id), "user_type": user.user_type}, 201

@bp.post("/login")
def login():
    """
    ---
    post:
      summary: Аутентификация в системе
      requestBody:
        required: true
        content:
          application/json:
            schema: AuthRequestSchema
      responses:
        '200':
          description: Пользователь аутентифицирован
          content:
            application/json:
              schema: AuthResponseSchema
        '401':
          description: Имя пользователя и/или пароль введены неверно
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Auth
    """
    data = request.get_json()
    username = data["username"].lower()
    password = data["password"]
    user = User.query.filter_by(username=username).first()
    if not user or not verify_password(user.password, password):
        return {"msg": "bad credentials"}, 401
    if password_needs_rehash(user.password):
        user.password = hash_password(password)
        db.session.commit()
    additional_claims = {"role": user.user_type}
    access = create_access_token(identity=str(user.id), additional_claims=additional_claims)
    refresh = create_refresh_token(identity=str(user.id))
    return {"access_token": access, "refresh_token": refresh}

@bp.post("/refresh")
@jwt_required(refresh=True)
def refresh():
    """
    ---
    post:
      summary: Обновляет токен доступа по токену обновления
      requestBody:
        required: true
        content:
          application/json:
            schema: RefreshSchema
      responses:
        '200':
          description: Пользователь аутентифицирован
          content:
            application/json:
              schema: RefreshTokenSchema
        '401':
          description: Имя пользователя и/или пароль введены неверно
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Auth
    """
    identity = parse_uuid(get_jwt_identity(), "identity")
    user = db.session.get(User, identity)
    if not user:
        return {"msg": "user not found"}, 404
    additional_claims = {"role": user.user_type}
    new_access = create_access_token(identity=str(identity), additional_claims=additional_claims)
    return {"access_token": new_access}
