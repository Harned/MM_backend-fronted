from flask import Blueprint, request, jsonify
from app.common.decorators import role_required
from .service import get_parent_child_attendance, get_parent_children, get_parent_profile#, update_parent
from flask_jwt_extended import jwt_required

bp = Blueprint('parent', __name__)

# @bp.get('/<parent_id>')
# def list_schedule(parent_id):
#     """
#     ---
#     get:
#       summary: Получает информацию о родителе
#       parameters:
#         - in: path
#           name: parent_id
#           type: string
#           required: true
#       responses:
#         '200':
#           description: Получена информация о родителе
#           content:
#             application/json:
#               schema: UserSchema
#         '401':
#           description: Неавторизованный пользователь
#           content:
#             application/json:
#               schema: ErrorSchema
#         '404':
#           description: Родитель не найден
#           content:
#             application/json:
#               schema: ErrorSchema
#       tags:
#         - Parent
#     """
#     p_schedule = get_parent_schedule(parent_id)

#     if not p_schedule:
#         return jsonify({"error": "No parent with this id"}), 404

#     return jsonify(p_schedule), 200

@bp.get('/<parent_id>/profile')
@jwt_required()
def get_profile(parent_id):
    """
    ---
    get:
      summary: Получает информацию о родителе
      parameters:
        - in: path
          name: parent_id
          type: string
          required: true
      responses:
        '200':
          description: Получена информация о родителе
          content:
            application/json:
              schema: ParentProfile
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Родитель не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Parent
    """
    profile = get_parent_profile(parent_id)

    if not profile:
        return jsonify({"error": "No parent with this id"}), 404

    return jsonify(profile[0]), 200
@bp.get('/<parent_id>/attendance')
@jwt_required()
def list_child_attendance(parent_id):
    """
    ---
    get:
      summary: Получает информацию о посещаемости для родителя
      parameters:
        - in: path
          name: parent_id
          type: string
          required: true
      responses:
        '200':
          description: Получена информация о посещаемости для родителе
          content:
            application/json:
              schema: 
                type: array
                items:
                  $ref: '#/components/schemas/Attendance'
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Родитель не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Parent
    """
    
    attendance = get_parent_child_attendance(parent_id)

    if not attendance:
        return jsonify({"error": "No parent with this id"}), 404

    return jsonify(attendance), 200

@bp.get('/<parent_id>/children')
@jwt_required()
def list_children(parent_id):
    """
    ---
    get:
      summary: Получает информацию о детях родителя
      parameters:
        - in: path
          name: parent_id
          type: string
          required: true
      responses:
        '200':
          description: Получена информация о детях родителя
          content:
            application/json:
              schema: 
                type: array
                items:
                  $ref: '#/components/schemas/ParentsChild'
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Родитель не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Parent
    """
    children = get_parent_children(parent_id)

    if not children:
        return jsonify({"error": "No parent with this id"}), 404

    return jsonify(children), 200

# @bp.patch('/<parent_id>')
# @jwt_required()
# @role_required("admin")
# def patch_parent(parent_id):
#     try:
#         parent = update_parent(parent_id, request.get_json())
#     except ValueError as exc:
#         return jsonify({"msg": str(exc)}), 400

#     if not parent:
#         return jsonify({"error": "Parent not found"}), 404

#     return jsonify(parent), 200