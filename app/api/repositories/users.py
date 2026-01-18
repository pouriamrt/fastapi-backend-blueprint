from typing import Optional, List
from api.models.users import User
from api.db.database import get_db_session

class UserRepository:
    async def create(self, name: str) -> User:
        # Example: async database operation
        async with get_db_session() as session:
            # In real implementation, would insert into database
            user = User(id=None, name=name)
            # Simulate saving
            user.id = 1
            return user

    async def get_by_id(self, user_id: int) -> Optional[User]:
        # Example: async database query
        async with get_db_session() as session:
            # In real implementation, would query database
            if user_id == 1:
                return User(id=1, name="Example User")
            return None

    async def list_all(self) -> List[User]:
        # Example: async database query
        async with get_db_session() as session:
            # In real implementation, would query database
            return [User(id=1, name="Example User")]
