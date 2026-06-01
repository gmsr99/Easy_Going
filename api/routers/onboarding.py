"""
Onboarding multi-tenant: registo de nova organização e convites de equipa.
Usa o cliente Supabase (HTTPS/REST) em vez de ligação directa ao Postgres,
para evitar dependência do host/pooler da BD.
"""
import os
import re
from typing import Optional

import requests as req
from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel
from supabase import create_client, Client

from auth import get_current_user_required

router = APIRouter(prefix="/api/onboarding", tags=["Onboarding"])

SUPABASE_URL = os.getenv("SUPABASE_URL", "").rstrip("/")
SUPABASE_SERVICE_KEY = os.getenv("SUPABASE_SERVICE_KEY", "")


def _get_sb() -> Client:
    """Supabase client com service role (bypassa RLS)."""
    if not SUPABASE_URL or not SUPABASE_SERVICE_KEY:
        raise HTTPException(status_code=500, detail="SUPABASE_URL / SUPABASE_SERVICE_KEY não configurados.")
    return create_client(SUPABASE_URL, SUPABASE_SERVICE_KEY)


def _auth_headers() -> dict:
    return {
        "apikey": SUPABASE_SERVICE_KEY,
        "Authorization": f"Bearer {SUPABASE_SERVICE_KEY}",
        "Content-Type": "application/json",
    }


def _slugify(text: str) -> str:
    s = text.lower().strip()
    s = re.sub(r"[^\w\s-]", "", s)
    s = re.sub(r"[\s_-]+", "-", s)
    return s.strip("-")[:60] or "org"


# ── Schemas ───────────────────────────────────────────────────────────────────

class RegistarOrgRequest(BaseModel):
    org_nome: str
    org_tipo: str = "ipss"
    admin_nome: str
    admin_email: str
    admin_password: str


class ConviteRequest(BaseModel):
    email: str
    permission_level_id: Optional[int] = None


# ── Endpoints ─────────────────────────────────────────────────────────────────

@router.post("/registar")
def registar_organizacao(body: RegistarOrgRequest):
    """
    Registo de nova organização + conta admin.
    Rota pública — sem autenticação.
    """
    sb = _get_sb()

    # Gerar slug único
    base_slug = _slugify(body.org_nome)
    existing = sb.table("organizacoes").select("id").ilike("slug", f"{base_slug}%").execute()
    count = len(existing.data)
    slug = base_slug if count == 0 else f"{base_slug}-{count + 1}"

    # 1. Criar a organização
    org_res = sb.table("organizacoes").insert({
        "nome": body.org_nome,
        "slug": slug,
        "tipo": body.org_tipo,
        "app_name": body.org_nome,
        "ativo": True,
    }).execute()

    if not org_res.data:
        raise HTTPException(status_code=500, detail="Erro ao criar organização na BD.")

    org_id = org_res.data[0]["id"]

    # 2. Criar utilizador admin via Supabase Auth Admin API
    resp = req.post(
        f"{SUPABASE_URL}/auth/v1/admin/users",
        headers=_auth_headers(),
        json={
            "email": body.admin_email,
            "password": body.admin_password,
            "email_confirm": True,
            "user_metadata": {
                "full_name": body.admin_nome,
                "role": "coordenador",
                "organizacao_id": org_id,
            },
        },
        timeout=10,
    )

    if not resp.ok:
        # Rollback: apagar org criada
        sb.table("organizacoes").delete().eq("id", org_id).execute()
        detail = resp.json().get("msg") or resp.json().get("message") or resp.text
        raise HTTPException(status_code=400, detail=f"Erro ao criar utilizador: {detail}")

    user_id = resp.json().get("id")

    # 3. Garantir que o profile tem is_coordenacao e organizacao_id corretos
    # (o trigger handle_new_user já deve ter criado o profile)
    sb.table("profiles").update({
        "is_coordenacao": True,
        "organizacao_id": org_id,
    }).eq("id", user_id).execute()

    return {"org_id": org_id, "user_id": user_id}


@router.post("/convites")
def criar_convite(body: ConviteRequest, user=Depends(get_current_user_required)):
    """Convida um membro para a organização do utilizador autenticado."""
    org_id = user.get("organizacao_id")
    if not org_id:
        raise HTTPException(status_code=400, detail="Utilizador sem organização associada.")

    sb = _get_sb()

    # Verificar convite duplicado pendente
    dup = sb.table("convites").select("id").eq("organizacao_id", org_id).eq("email", body.email).eq("estado", "pendente").execute()
    if dup.data:
        raise HTTPException(status_code=409, detail="Já existe um convite pendente para este email.")

    # Registar na BD
    sb.table("convites").insert({
        "organizacao_id": org_id,
        "email": body.email,
        "permission_level_id": body.permission_level_id,
        "convidado_por": user.get("sub"),
    }).execute()

    # Enviar convite via Supabase Admin API
    resp = req.post(
        f"{SUPABASE_URL}/auth/v1/invite",
        headers=_auth_headers(),
        json={
            "email": body.email,
            "data": {
                "organizacao_id": org_id,
                "permission_level_id": body.permission_level_id,
            },
        },
        timeout=10,
    )

    if not resp.ok:
        detail = resp.json().get("msg") or resp.json().get("message") or resp.text
        raise HTTPException(status_code=400, detail=f"Erro ao enviar convite: {detail}")

    return {"message": f"Convite enviado para {body.email}."}


@router.get("/convites")
def listar_convites(user=Depends(get_current_user_required)):
    """Lista os convites da organização do utilizador autenticado."""
    org_id = user.get("organizacao_id")
    if not org_id:
        raise HTTPException(status_code=400, detail="Utilizador sem organização.")

    sb = _get_sb()
    res = sb.table("convites").select("*").eq("organizacao_id", org_id).order("criado_em", desc=True).execute()
    return res.data


@router.delete("/convites/{convite_id}")
def cancelar_convite(convite_id: str, user=Depends(get_current_user_required)):
    """Cancela um convite pendente."""
    org_id = user.get("organizacao_id")
    if not org_id:
        raise HTTPException(status_code=400, detail="Utilizador sem organização.")

    sb = _get_sb()
    res = sb.table("convites").delete().eq("id", convite_id).eq("organizacao_id", org_id).eq("estado", "pendente").execute()
    if not res.data:
        raise HTTPException(status_code=404, detail="Convite não encontrado ou já processado.")
    return {"message": "Convite cancelado."}
