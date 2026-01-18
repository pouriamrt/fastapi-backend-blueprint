from typing import Optional, List
from api.models.users import User
from api.repositories.users import UserRepository
from api.schemas.users import UserOut, UserOutV2

class UserService:
    def __init__(self, repository: UserRepository):
        self.repository = repository

    async def create_user(self, name: str) -> UserOut:
        user = await self.repository.create(name)
        return UserOut(id=user.id, name=user.name)

    async def get_user(self, user_id: int) -> Optional[UserOut]:
        user = await self.repository.get_by_id(user_id)
        if not user:
            return None
        return UserOut(id=user.id, name=user.name)

    async def list_users(self) -> List[UserOut]:
        users = await self.repository.list_all()
        return [UserOut(id=u.id, name=u.name) for u in users]

    async def get_user_v2(self, user_id: int) -> Optional[UserOutV2]:
        user = await self.repository.get_by_id(user_id)
        if not user:
            return None
        return UserOutV2(id=user.id, name=user.name, flags=["verified"])

    async def list_users_v2(self) -> List[UserOutV2]:
        users = await self.repository.list_all()
        return [UserOutV2(id=u.id, name=u.name, flags=["verified"]) for u in users]
