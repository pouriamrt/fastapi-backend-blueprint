from typing import Optional, Dict, Any
import httpx
from api.core.config import settings

class ExternalAPIClient:
    def __init__(self, base_url: str):
        self.base_url = base_url
        self.client = httpx.AsyncClient()

    async def get(self, endpoint: str) -> Optional[Dict[str, Any]]:
        """Example external API GET request."""
        try:
            response = await self.client.get(f"{self.base_url}{endpoint}")
            response.raise_for_status()
            return response.json()
        except httpx.HTTPError:
            return None

    async def close(self):
        await self.client.aclose()
