import os
from pathlib import Path
from dotenv import load_dotenv

# --------------------------------------------------
# LOAD ENV FIRST (before importing anything else)
# --------------------------------------------------
env_path = Path(__file__).resolve().parent / ".env"
load_dotenv(dotenv_path=env_path)

# --------------------------------------------------
# NOW IMPORT FASTAPI + ROUTES
# --------------------------------------------------
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routes.ai_moderation import router as ai_moderation_router

# --------------------------------------------------
# INIT FASTAPI
# --------------------------------------------------
app = FastAPI(
    title="Connext AI Moderation Service",
    description="Lightweight microservice for AI text moderation",
    version="1.0.0"
)

# --------------------------------------------------
# CORS (Flutter localhost safe)
# --------------------------------------------------
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --------------------------------------------------
# ROUTERS
# --------------------------------------------------
app.include_router(ai_moderation_router, prefix="/ai")

# --------------------------------------------------
# HEALTH CHECK
# --------------------------------------------------
@app.get("/")
async def root():
    return {
        "status": "ok",
        "service": "Connext AI Moderation Service"
    }

# --------------------------------------------------
# RUN SERVER
# --------------------------------------------------
if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)