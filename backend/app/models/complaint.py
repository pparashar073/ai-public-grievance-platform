from sqlalchemy import Column, Integer, String, Text, DateTime, Numeric, ForeignKey, func
from app.core.database import Base


class Complaint(Base):
    __tablename__ = "complaints"

    id = Column(Integer, primary_key=True, autoincrement=True)
    complaint_number = Column(String(30), nullable=False, unique=True)

    citizen_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    department_id = Column(Integer, ForeignKey("departments.id"), nullable=False)
    assigned_officer_id = Column(Integer, ForeignKey("users.id"))
    subcategory_id = Column(Integer, ForeignKey("subcategories.id"), nullable=False)

    title = Column(String(200), nullable=False)
    description = Column(Text, nullable=False)
    priority = Column(String(20), default="Medium")
    status = Column(String(30), default="Submitted")

    ai_quality_score = Column(Numeric(5, 2))
    ai_priority = Column(String(20))
    ai_department_confidence = Column(Numeric(5, 2))

    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
    resolved_at = Column(DateTime, nullable=True)