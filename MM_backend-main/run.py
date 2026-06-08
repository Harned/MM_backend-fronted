from app import create_app
import os

app = create_app()

if __name__ == "__main__":
    app.run(
        host=os.getenv("FLASK_RUN_HOST", "0.0.0.0"),
        port=int(os.getenv("FLASK_RUN_PORT", 5050)),
        debug=os.getenv("FLASK_DEBUG", "false").lower() == "true"
    )
