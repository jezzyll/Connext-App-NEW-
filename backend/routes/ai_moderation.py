from fastapi import APIRouter
from pydantic import BaseModel
from services.ai_moderation_service import check_toxicity

router = APIRouter(tags=["AI Moderation"])

class ModerationRequest(BaseModel):
    text: str

class ModerationResponse(BaseModel):
    is_toxic: bool
    categories: list[str]
    scores: dict[str, float]

@router.post("/moderate", response_model=ModerationResponse)
async def moderate_text(request: ModerationRequest):
    try:
        result = await check_toxicity(request.text)
        return result
    except Exception as e:
        # Fail-open rule: If API fails, return is_toxic = False
        return {
            "is_toxic": False,
            "categories": [],
            "scores": {}
        }
