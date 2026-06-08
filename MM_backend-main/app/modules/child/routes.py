from flask import Blueprint, request, jsonify
from .service import get_child_profile, update_child # get_students_with_info,
from app.common.decorators import role_required
from flask_jwt_extended import jwt_required

bp = Blueprint('child', __name__)

# @bp.get('/all')
# @jwt_required()
# def list_sstudents_with_info():
#     """
#     ---
#     get:
#       summary: Получает информацию о всех посещениях всех детей
#       responses:
#         '200':
#           description: Информация получена
#           content:
#             application/json:
#               schema: ChildSchema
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
#     s_info = get_students_with_info()

#     return jsonify(s_info), 200

@bp.get('/<uuid:child_id>/profile')
@jwt_required()
def get_profile(child_id):
    """
    ---
    get:
      summary: Получает информацию о ребёнке
      parameters:
        - in: path
          name: child_id
          type: string
          required: true
      responses:
        '200':
          description: Получена информация о ребёнке
          content:
            application/json:
              schema: ChildUserSchema
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Ребёнок не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Child
    """
    profile = get_child_profile(child_id)
    if not profile:
        return jsonify({"error": "Child not found"}), 404
    return jsonify(profile), 200

@bp.patch('/<child_id>')
@jwt_required()
@role_required("admin")
def patch_child(child_id):
    """
    ---
    patch:
      summary: Изменяет информацию о ребёнке
      requestBody:
        required: true
        content:
          application/json:
            schema: ChildPatch
      parameters:
        - in: path
          name: child_id
          type: string
          required: true
      responses:
        '200':
          description: Информация о ребёнке изменена
          content:
            application/json:
              schema: ChildSchema
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '400':
          description: Неправильный запрос
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Ребёнок не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Child
    """
    try:
        child = update_child(child_id, request.get_json())
    except ValueError as exc:
        return jsonify({"msg": str(exc)}), 400

    if not child:
        return jsonify({"error": "Child not found"}), 404

    return jsonify(child), 200