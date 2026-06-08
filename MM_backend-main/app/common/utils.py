import uuid
from datetime import date
from typing import Optional


def parse_uuid(value, field_name: str):
    if value is None:
        return None
    if isinstance(value, uuid.UUID):
        return value
    try:
        return uuid.UUID(str(value))
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{field_name} must be a valid UUID") from exc


def parse_int(value, field_name: str):
    if value is None:
        return None
    if isinstance(value, bool):
        raise ValueError(f"{field_name} must be an integer")
    try:
        return int(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{field_name} must be an integer") from exc


def parse_date(value, field_name: str):
    if value is None:
        return None
    if isinstance(value, date):
        return value
    try:
        return date.fromisoformat(str(value))
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{field_name} must be in YYYY-MM-DD format") from exc


def validate_patch_fields(data: Optional[dict], allowed_fields: set):
    if not isinstance(data, dict) or not data:
        raise ValueError("Request body must contain at least one field")

    unknown_fields = sorted(set(data) - allowed_fields)
    if unknown_fields:
        fields = ", ".join(unknown_fields)
        raise ValueError(f"Unsupported fields: {fields}")
