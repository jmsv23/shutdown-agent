from fastapi import HTTPException, Security
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.config import settings
from app.logger import logger

security_scheme = HTTPBearer()


def validate_token(
    credentials: HTTPAuthorizationCredentials = Security(security_scheme),
) -> str:
    if credentials.credentials != settings.TOKEN:
        logger.warning("Invalid token attempt from %s", "unknown")
        raise HTTPException(status_code=401, detail="Invalid token")
    return credentials.credentials


def validate_token_from_body(token: str) -> str:
    if not settings.TOKEN:
        logger.error("TOKEN not configured in .env")
        raise HTTPException(status_code=500, detail="Server misconfiguration")
    if token != settings.TOKEN:
        logger.warning("Invalid token attempt")
        raise HTTPException(status_code=401, detail="Invalid token")
    return token
