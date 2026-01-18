from fastapi import APIRouter, Depends, HTTPException, status
from api.schemas.users import UserOut
from api.services.users import UserService
from api.api.v1.dependencies import get_user_service

router = APIRouter()

@router.get("", response_model=list[UserOut])
async def list_users(service: UserService = Depends(get_user_service)):
    return await service.list_users()

@router.get("/{user_id}", response_model=UserOut)
async def get_user(user_id: int, service: UserService = Depends(get_user_service)):
    user = await service.get_user(user_id)
    if not user:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    return user

@router.post("", response_model=UserOut, status_code=status.HTTP_201_CREATED)
async def create_user(
    name: str,
    service: UserService = Depends(get_user_service)
):
    return await service.create_user(name)
