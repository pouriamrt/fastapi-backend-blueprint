from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    ENV: str = "dev"
    VERSION: str = "0.1.0"
    DATABASE_URL: str
    LOG_LEVEL: str = "INFO"

    class Config:
        env_file = ".env"

settings = Settings()
