from flask import Blueprint, request, jsonify
from .service import get_courses, get_course
from flask_jwt_extended import jwt_required

bp = Blueprint('course', __name__)

@bp.get('/all')
@jwt_required()
def list_courses():
    """
    ---
    get:
      summary: Получает информацию о всех курсах
      responses:
        '200':
          description: Получена информация о всех курсах
          content:
            application/json:
              schema:
                type: array
                items:
                   $ref: '#/components/schemas/Course'
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Course
    """
    courses = get_courses()

    return jsonify(courses), 200

@bp.get('/<course_id>')
@jwt_required()
def list_schedule(course_id):
    """
    ---
    get:
      summary: Получает информацию о курсе
      parameters:
        - in: path
          name: course_id
          type: string
          required: true
      responses:
        '200':
          description: Получена информация о курсе
          content:
            application/json:
              schema: CourseSchema
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Нет курса с таким ID
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Course
    """
    course = get_course(course_id)

    if not course:
        return jsonify({"error": "No course with this id"}), 404

    return jsonify(course), 200