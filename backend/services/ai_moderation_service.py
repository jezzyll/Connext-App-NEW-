BAD_WORDS = [
    "kill",
    "die",
    "worthless",
    "hate",
    "stupid",
    "idiot"
]

async def check_toxicity(text: str) -> dict:
    """
    Simple rule-based toxicity detection.
    Completely offline.
    Zero cost.
    Safe for MVP/demo.
    """

    if not text or not text.strip():
        return {
            "is_toxic": False,
            "categories": [],
            "scores": {}
        }

    text_lower = text.lower()

    found = [word for word in BAD_WORDS if word in text_lower]

    return {
        "is_toxic": len(found) > 0,
        "categories": found,
        "scores": {}
    }