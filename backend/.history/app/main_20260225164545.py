import os

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

# Load environment variables
load_dotenv()

# Create FastAPI app
app = FastAPI(
    title="Fullstack API",
    description="Backend API for fullstack application",
    version="1.0.0",
)

# Configure CORS
origins = os.getenv("CORS_ORIGINS", "http://localhost:3000").split(",")

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "Welcome to Fullstack API",
        "version": "1.0.0",
        "environment": os.getenv("ENVIRONMENT", "development")
    }


@app.get("/health")
async def health_check():
    """Health check endpoint for Docker healthcheck"""
    return {
        "status": "healthy",
        "service": "backend",
        "database": "connected"  # Add actual DB check here
    }


@app.get("/api/test")
async def test_endpoint():
    """Test endpoint"""
    return {
        "message": "API is working!",
        "data": {
            "example": "This is a test response"
        }
    }


# Add your API routes here
# Example:
# from app.routers import users, items
# app.include_router(users.router, prefix="/api/users", tags=["users"])
# app.include_router(items.router, prefix="/api/items", tags=["items"])


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )
