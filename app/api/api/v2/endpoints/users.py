from fastapi import APIRouter, Depends, HTTPException, status
from api.schemas.users import UserOutV2
from api.services.users import UserService
from api.api.v2.dependencies import get_user_service

router = APIRouter()

@router.get("", response_model=list[UserOutV2])
async def list_users(service: UserService = Depends(get_user_service)):
    return await service.list_users_v2()

@router.get("/{user_id}", response_model=UserOutV2)
async def get_user(user_id: int, service: UserService = Depends(get_user_service)):
    user = await service.get_user_v2(user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user
