from typing import Any
from fastapi import HTTPException, status

def validate_not_empty(value: Any, field_name: str = "value"):
    """Validate that a value is not empty."""
    if not value:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"{field_name} cannot be empty"
        )
    return value

def validate_positive_int(value: int, field_name: str = "value"):
    """Validate that an integer is positive."""
    if value <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"{field_name} must be positive"
        )
    return value
