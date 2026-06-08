from flask import Blueprint, request, jsonify
from app.common.decorators import role_required
from flask_jwt_extended import jwt_required
from .service import get_teacher_groups, get_teacher_lessons, update_teacher, get_teacher_children

bp = Blueprint('teacher', __name__)

@bp.get('/<teacher_id>/groups')
@jwt_required()
def list_groups(teacher_id):
    """
    ---
    get:
      summary: Получает список групп для преподавателя
      responses:
        '200':
          description: Получены группы заданного преподавателя
          content:
            application/json:
              schema: 
                type: array
                items:
                   $ref: '#/components/schemas/GroupSchema'
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Преподаватель не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Teacher
    """
    groups = get_teacher_groups(teacher_id)
    if not groups:
        return jsonify({"error": "Teacher not found"}), 404
    
    return jsonify(groups), 200

@bp.get('/<teacher_id>/schedule')
@jwt_required()
def list_schedule(teacher_id):
    """
    ---
    get:
      summary: Получает расписание для преподавателя
      responses:
        '200':
          description: Получено расписание для преподавателя
          content:
            application/json:
              schema: 
                type: array
                items:
                   $ref: '#/components/schemas/LessonSchema'
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Преподаватель не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Teacher
    """
    schedule = get_teacher_lessons(teacher_id)
    if not schedule:
        return jsonify({"error": "Teacher not found"}), 404
    return jsonify(schedule), 200

@bp.get('/<teacher_id>/children')
@jwt_required()
def list_children(teacher_id):
    children = get_teacher_children(teacher_id)
    if not children:
        return jsonify({"error": "Teacher not found"}), 404
    return jsonify(children), 200

@bp.patch('/<teacher_id>')
@jwt_required()
@role_required("admin")
def patch_teacher(teacher_id):
    try:
        teacher = update_teacher(teacher_id, request.get_json())
    except ValueError as exc:
        return jsonify({"msg": str(exc)}), 400

    if not teacher:
        return jsonify({"error": "Teacher not found"}), 404

    return jsonify(teacher), 200