from apispec import APISpec
from apispec.ext.marshmallow import MarshmallowPlugin
from apispec_webframeworks.flask import FlaskPlugin
from marshmallow import Schema, fields
from enum import Enum

DOCS_FILENAME = 'openapi.yaml'

class Roles(Enum):
    teacher = "teacher"
    child = "child"
    parent = "parent"
    admin = "admin"

class TypeTeach(Enum):
    teacher = "teacher"
    assistant = "assistant"

class GroupType(Enum):
    basic = "basic"
    advanced = "advanced"


class UserSchema(Schema):
    id = fields.UUID(required=True)
    application_id = fields.UUID(required=False)
    name = fields.String(required=True)
    surname = fields.String(required=True)
    patronymic = fields.String(required=False)
    username = fields.String(required=True)
    phone = fields.String(required=False, load_default="+79999999999")
    email = fields.Email(required=False)
    address = fields.String(required=False)
    temp_password = fields.Boolean(required=True)
    is_active = fields.Boolean(required=True)
    role = fields.Enum(required=True, enum=Roles)
    avatar_url = fields.String(required=False)
    
class ChildUserSchema(Schema):
    user_id = fields.UUID()
    parent_id = fields.UUID()
    birth_day = fields.Date()
    class_number = fields.Integer()
    day_of_week = fields.String()
    time_set = fields.Time()
    name_course = fields.String()
    name = fields.String()
    surname = fields.String()
    patronymic = fields.String()
    username = fields.String()
    phone = fields.String(load_default="+79999999999")
    email = fields.Email()
    address = fields.String()
    school_name = fields.String()

class CourseSchema(Schema):
    id = fields.UUID(required=True)
    name_course = fields.String(required=True)
    min_class = fields.Integer(required=True)
    max_class = fields.Integer(required=True)
    max_students = fields.Integer(required=True)
    description = fields.String(required=False)

class ParentSchema(Schema):
    id = fields.UUID(required=True)
    user_id = fields.UUID(required=True)

class ChildSchema(Schema):
    id = fields.UUID(required=True)
    user_id = fields.UUID(required=True)
    parent_id = fields.UUID(required=False)
    school_name = fields.String(required=True)
    class_number = fields.Integer(required=True)
    birth_day = fields.Date(required=True)

class ParentsChildSchema(Schema):
    child_id = fields.UUID()
    email = fields.Email()
    phone = fields.String(load_default="+79999999999")
    school_name = fields.String()
    class_number = fields.Integer()
    birth_day = fields.Date()
    name = fields.String()
    surname = fields.String()
    patronymic = fields.String()

class TeacherSchema(Schema):
    id = fields.UUID(required=True)
    user_id = fields.UUID(required=True)
    work_experience = fields.Integer(required=True)
    work_place = fields.String(required=True)
    teacher_type = fields.Enum(required=True, enum=TypeTeach)

class GroupSchema(Schema):
    group_id = fields.UUID()
    group_type = fields.Enum(enum=GroupType)
    name_course = fields.String()
    day_of_week = fields.String()
    student_count = fields.Integer()
    time_set = fields.Time()

class LessonSchema(Schema):
    group_id = fields.UUID()
    group_type = fields.Enum(enum=GroupType)
    name_course = fields.String()
    day_of_week = fields.String()
    student_count = fields.Integer()
    time_set = fields.Time()
    lesson_date = fields.Date()
    lesson_topic = fields.String()
    number_room = fields.Integer()
    room_address = fields.String()

class AttendanceSchema(Schema):
    attendance_comment = fields.String()
    attendance_status = fields.String()
    child_full_name = fields.String()
    child_id = fields.UUID()
    class_number = fields.Integer()
    day_of_week = fields.String()
    is_present = fields.Boolean()
    lesson_date = fields.DateTime()
    lesson_topic = fields.String()
    name_course = fields.String()
    number_room = fields.Integer()
    room_address = fields.String()
    time_set = fields.String()

class CreateUserRequestSchema(Schema):
    username = fields.String(required=True)
    email = fields.Email(required=True)

class AuthRequestSchema(Schema):
    username = fields.String(required=True)
    password = fields.String(required=True)

class AuthResponseSchema(Schema):
    access_token = fields.String()
    refresh_token = fields.String()

class ChildPatchSchema(Schema):
    parent_id = fields.UUID()
    school_name = fields.String()
    class_number = fields.Integer()
    birth_day = fields.Date()

class ParentProfileSchema(Schema):
    address = fields.String()
    children_count = fields.Integer()
    email = fields.Email()
    id = fields.UUID()
    name = fields.String()
    patronymic = fields.String()
    phone = fields.String(load_default="+79999999999")
    surname = fields.String()
    username = fields.String()

class RegisterSchema(Schema):
    application_id =  fields.UUID()
    name = fields.String()
    surname = fields.String()
    patronymic = fields.String()
    username = fields.String(required=True)
    password = fields.String(required=True)
    phone = fields.String(load_default="+79999999999")
    email = fields.Email()
    address = fields.String()
    temp_password = fields.Boolean()
    is_active = fields.Boolean()
    user_type = fields.Enum(required=True, enum=Roles)
    avatar_url = fields.String()

class UserCreatedResponseSchema(Schema):
    msg = fields.String(load_default="User created")
    user_id = fields.UUID()
    user_type = fields.Enum(enum=Roles)

class RefreshSchema(Schema):
    refresh_token = fields.String()

class RefreshTokenSchema(Schema):
    access_token = fields.String()

class ErrorSchema(Schema):
    msg = fields.String(required=False)


def get_apispec(app):
    """ Формируем объект APISpec.

    :param app: объект Flask приложения
    """
    spec = APISpec(
        title="Малый Матфак API",
        version="1.2.0",
        openapi_version="3.0.3",
        plugins=[FlaskPlugin(), MarshmallowPlugin()],
    )

    #api_key_scheme = {"type": "apiKey", "in": "header", "name": "X-API-Key"}
    jwt_scheme = {"type": "http", "scheme": "bearer", "bearerFormat": "JWT"}

    #spec.components.security_scheme("api_key", api_key_scheme)
    spec.components.security_scheme("jwt", jwt_scheme)

    spec.options["security"] = [{"jwt": []}]

    spec.components.schema("User", schema=UserSchema)
    spec.components.schema("Course", schema=CourseSchema)
    spec.components.schema("Parent", schema=ParentSchema)
    spec.components.schema("Child", schema=ChildSchema)
    spec.components.schema("Teacher", schema=TeacherSchema)
    spec.components.schema("Attendance", schema=AttendanceSchema)
    spec.components.schema("GroupSchema", schema=GroupSchema)
    spec.components.schema("LessonSchema", schema=LessonSchema)
    spec.components.schema("CreateUserRequest", schema=CreateUserRequestSchema)
    spec.components.schema("AuthRequest", schema=AuthRequestSchema)
    spec.components.schema("AuthResponse", schema=AuthResponseSchema)
    spec.components.schema("ChildPatch", schema=ChildPatchSchema)
    spec.components.schema("ParentProfile", schema=ParentProfileSchema)
    spec.components.schema("ParentsChild", schema=ParentsChildSchema)
    spec.components.schema("RegisterRequest", schema=RegisterSchema)
    spec.components.schema("UserCreatedResponse", schema=UserCreatedResponseSchema)
    spec.components.schema("Error", schema=ErrorSchema)

    create_tags(spec)

    load_docstrings(spec, app)

    write_yaml_file(spec)

    return spec

def create_tags(spec):
    """ Создаем теги.

    :param spec: объект APISpec для сохранения тегов
    """
    tags = [{'name': 'Child', 'description': 'Ребёнок'}, 
            {'name': 'Course', 'description': 'Курс'}, 
            {'name': 'Parent', 'description': 'Родитель'}, 
            {'name': 'Users', 'description': 'Пользователь'},
            {'name': 'Teacher', 'description': 'Учитель'},
            {'name': 'Auth', 'description': 'Аутентификация'}]

    for tag in tags:
        spec.tag(tag)

def load_docstrings(spec, app):
    """ Загружаем описание API.

   :param spec: объект APISpec, куда загружаем описание функций
   :param app: экземпляр Flask приложения, откуда берем описание функций
    """
    with app.test_request_context():
        for fn_name in app.view_functions:
            if fn_name == 'static':
                continue
            print(f"Загружаем описание функций: {fn_name}")
            view_fn = app.view_functions[fn_name]
            spec.path(view=view_fn)

def write_yaml_file(spec: APISpec):
    """ Экспортируем объект APISpec в YAML файл.

    :param spec: объект APISpec
    """
    with open(DOCS_FILENAME, 'w') as file:
        file.write(spec.to_yaml())