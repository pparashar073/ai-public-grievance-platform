from fastapi import FastAPI
from sqlalchemy import text
from app.api.complaint import router as complaint_router
from app.core.database import engine

app = FastAPI(
    title="Government AI Grievance Platform",
    description="AI-powered public grievance management system",
    version="1.0.0"
)
app.include_router(complaint_router)

@app.get("/")
def home():
    return {
        "message": "Government AI Grievance Platform API is running"
    }


@app.get("/health/database")
def database_health():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        return {
            "status": "healthy",
            "database": "connected"
        }

    except Exception as e:
        print(f"Database connection error: {e}")

        return {
            "status": "unhealthy",
            "database": "connection failed",
            "error": str(e)
        }