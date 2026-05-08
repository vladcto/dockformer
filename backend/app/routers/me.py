from fastapi import APIRouter, Depends

from ..deps import get_current_user
from ..models import User
from ..schemas import MeOut

router = APIRouter(tags=["me"])


@router.get("/me", response_model=MeOut)
def me(user: User = Depends(get_current_user)) -> MeOut:
    return MeOut(email=user.email, storage="device")
