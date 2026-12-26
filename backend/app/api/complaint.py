from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.schemas.complaint import ComplaintResponse
from app.core.database import get_db
from app.models import Complaint
from fastapi import APIRouter, Depends, HTTPException, Query
router = APIRouter(
    prefix="/complaints",
    tags=["Complaints"]
)


@router.get("/", response_model=list[ComplaintResponse])
def get_complaints(
    skip: int = Query(default=0, ge=0),
    limit: int = Query(default=10, ge=1, le=100),
    db: Session = Depends(get_db)
):
    complaints = (
        db.query(Complaint)
        .offset(skip)
        .limit(limit)
        .all()
    )

    return complaints


@router.get("/{complaint_id}", response_model=ComplaintResponse)
def get_complaint(
    complaint_id: int,
    db: Session = Depends(get_db)
):
    complaint = db.query(Complaint).filter(
        Complaint.id == complaint_id
    ).first()

    if not complaint:
        raise HTTPException(
            status_code=404,
            detail="Complaint not found"
        )

    return {
    "id": complaint.id,
    "complaint_number": complaint.complaint_number,
    "title": complaint.title,
    "description": complaint.description,
    "priority": complaint.priority,
    "status": complaint.status,
    "department_id": complaint.department_id,
    "citizen_id": complaint.citizen_id
}