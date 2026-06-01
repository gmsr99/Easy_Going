"""
Validação do JWT do Supabase usando JWKS (RS256).
Este projecto usa assimetric keys (RS256) — não há JWT secret manual.
O PyJWKClient obtém a chave pública do endpoint JWKS e faz cache automático.
"""
import os
import logging
from typing import Optional

import jwt
from jwt import PyJWKClient
from dotenv import load_dotenv
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

load_dotenv()

logger = logging.getLogger(__name__)

SUPABASE_URL = os.getenv("SUPABASE_URL", "").rstrip("/")
JWKS_URL = f"{SUPABASE_URL}/auth/v1/.well-known/jwks.json" if SUPABASE_URL else ""

# PyJWKClient faz fetch da chave pública e cache automático
# Suporta RS256 (este projecto) e HS256 (projetos mais antigos)
_jwks_client: Optional[PyJWKClient] = None
if JWKS_URL:
    try:
        _jwks_client = PyJWKClient(JWKS_URL, cache_keys=True)
        logger.info("JWKS client inicializado: %s", JWKS_URL)
    except Exception as e:
        logger.error("Erro ao inicializar JWKS client: %s", e)
else:
    logger.warning("SUPABASE_URL não definido — autenticação JWT desactivada.")

HTTP_BEARER = HTTPBearer(auto_error=False)


def _decode_jwt(token: str) -> Optional[dict]:
    """Valida o JWT usando a chave pública do JWKS do Supabase."""
    if not _jwks_client:
        return None
    try:
        signing_key = _jwks_client.get_signing_key_from_jwt(token)
        payload = jwt.decode(
            token,
            signing_key.key,
            algorithms=["RS256", "HS256"],
            audience="authenticated",
        )
        return payload
    except jwt.ExpiredSignatureError:
        logger.debug("JWT expirado.")
        return None
    except jwt.InvalidTokenError as e:
        logger.debug("JWT inválido: %s", e)
        return None
    except Exception as e:
        logger.warning("Erro inesperado na validação JWT: %s", e)
        return None


def get_current_user_optional(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(HTTP_BEARER),
) -> Optional[dict]:
    """
    Extrai e valida o JWT do Supabase.
    Retorna o payload se válido, None caso contrário (não falha o request).
    """
    if not credentials or not credentials.credentials:
        return None
    return _decode_jwt(credentials.credentials)


def get_current_user_required(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(HTTP_BEARER),
) -> dict:
    """Exige um JWT válido. Retorna 401 se ausente ou inválido."""
    user = get_current_user_optional(credentials)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Não autenticado. Token JWT ausente ou inválido.",
        )
    return user
