from datetime import datetime, timedelta, timezone
import bcrypt
from jose import JWTError, jwt
from api.config import get_settings

def hash_senha(senha: str) -> str:
    return bcrypt.hashpw(senha.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")

def verificar_senha(senha: str, hash: str) -> bool:
    return bcrypt.checkpw(senha.encode("utf-8"), hash.encode("utf-8"))

def criar_token(payload: dict) -> str:
    settings = get_settings()
    dados = payload.copy()
    expira = datetime.now(timezone.utc) + timedelta(hours=settings.jwt_expire_hours)
    dados["exp"] = expira
    return jwt.encode(dados, settings.app_secret_key, algorithm=settings.jwt_algorithm)

def decodificar_token(token: str) -> dict:
    settings = get_settings()
    return jwt.decode(token, settings.app_secret_key, algorithms=[settings.jwt_algorithm])
