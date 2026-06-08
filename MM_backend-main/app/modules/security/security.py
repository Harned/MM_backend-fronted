from argon2 import PasswordHasher
ph = PasswordHasher()

def hash_password(plain: str) -> str:
    return ph.hash(plain)

def verify_password(stored_hash: str, plain: str) -> bool:
    if not stored_hash:
        return False

    if not stored_hash.startswith("$argon2"):
        return stored_hash == plain

    try:
        return ph.verify(stored_hash, plain)
    except Exception:
        return False

def password_needs_rehash(stored_hash: str) -> bool:
    if not stored_hash or not stored_hash.startswith("$argon2"):
        return True

    try:
        return ph.check_needs_rehash(stored_hash)
    except Exception:
        return True
