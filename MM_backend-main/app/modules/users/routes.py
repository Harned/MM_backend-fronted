from flask import Blueprint, request, jsonify
from .service import get_all_users, create_user, get_user
from flask_jwt_extended import jwt_required

bp = Blueprint('users', __name__)

@bp.get('/')
@jwt_required()
def list_users():
    """
    ---
    get:
      summary: Получает список всех пользователей
      responses:
        '200':
          description: Получены все пользователи
          content:
            application/json:
              schema:
                type: array
                items:
                  $ref: '#/components/schemas/User'
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Users
    """
    return jsonify(get_all_users())

@bp.get('/user/<username>')
@jwt_required()
def get_user_info(username):
    """
    ---
    get:
      summary: Получает пользователя по username
      parameters:
        - in: path
          name: username
          type: string
          required: true
      responses:
        '200':
          description: Получен пользователь с этим username
          content:
            application/json:
              schema: UserSchema
        '401':
          description: Неавторизованный пользователь
          content:
            application/json:
              schema: ErrorSchema
        '404':
          description: Пользователь не найден
          content:
            application/json:
              schema: ErrorSchema
      tags:
        - Users
    """
    user = get_user(username)

    if not user:
        return jsonify({"error": "User not found"}), 404

    return jsonify(user.to_dict()), 200