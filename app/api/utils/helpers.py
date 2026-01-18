from typing import TypeVar, List, Callable, Awaitable
import asyncio

T = TypeVar('T')

async def batch_process(
    items: List[T],
    processor: Callable[[T], Awaitable[None]],
    batch_size: int = 10
):
    """Process items in batches."""
    for i in range(0, len(items), batch_size):
        batch = items[i:i + batch_size]
        await asyncio.gather(*[processor(item) for item in batch])
