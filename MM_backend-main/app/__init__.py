from flask import Flask, json
from .extensions import db, migrate
from .config import Config
from flask_jwt_extended import JWTManager
from .modules.auth import auth as auth_routes
from .modules.users import routes as users_routes
from .modules.parent import routes as parent_routes
from .modules.child import routes as child_routes
from .modules.course import routes as course_routes
from .modules.teacher import routes as teacher_routes
from .swagger import swagger_ui_blueprint, SWAGGER_URL
from .api_spec import get_apispec
from flask_cors import CORS

def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    # Инициализация расширений
    db.init_app(app)
    migrate.init_app(app, db)

    jwt = JWTManager(app)

    app.register_blueprint(swagger_ui_blueprint, url_prefix=SWAGGER_URL)

    # Регистрация модулей (blueprints)
    app.register_blueprint(auth_routes.bp, url_prefix='/auth')
    app.register_blueprint(users_routes.bp, url_prefix='/users')
    app.register_blueprint(parent_routes.bp, url_prefix='/parent')
    app.register_blueprint(child_routes.bp, url_prefix="/child")
    app.register_blueprint(course_routes.bp, url_prefix="/course")
    app.register_blueprint(teacher_routes.bp, url_prefix='/teacher')

    @app.route("/health")
    def health():
        return {"status": "ok"}

    @app.route('/swagger')
    def create_swagger_spec():
        return json.dumps(get_apispec(app).to_dict())

    CORS(app)

    return app
