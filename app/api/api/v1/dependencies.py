from api.services.users import UserService
from api.repositories.users import UserRepository

def get_user_service() -> UserService:
    repo = UserRepository()
    return UserService(repo)
