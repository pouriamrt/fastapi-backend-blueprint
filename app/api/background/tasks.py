from typing import Callable, Any
import asyncio
from api.utils.logging import get_logger

logger = get_logger(__name__)

async def background_task(func: Callable, *args: Any, **kwargs: Any):
    """Run a function as a background task."""
    try:
        await func(*args, **kwargs)
    except Exception as e:
        logger.error(f"Background task failed: {e}", exc_info=True)

def schedule_task(func: Callable, *args: Any, **kwargs: Any):
    """Schedule a background task."""
    asyncio.create_task(background_task(func, *args, **kwargs))
