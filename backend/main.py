from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routers import clothing, outfits, ai_chat

app = FastAPI(
    title="ClosetAI API",
    description="Tu estilista personal con inteligencia artificial",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(clothing.router)
app.include_router(outfits.router)
app.include_router(ai_chat.router)


@app.get("/")
async def root():
    return {"message": "ClosetAI API funcionando", "version": "1.0.0"}


@app.get("/health")
async def health():
    return {"status": "ok"}
