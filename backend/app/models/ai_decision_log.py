from sqlalchemy import Column, Integer, String, Text, Boolean, Numeric, JSON, DateTime, ForeignKey, func
from app.core.database import Base


class AIDecisionLog(Base):
    __tablename__ = "ai_decision_logs"

    id = Column(Integer, primary_key=True, autoincrement=True)
    complaint_id = Column(Integer, ForeignKey("complaints.id"), nullable=False)
    officer_id = Column(Integer, ForeignKey("users.id"))
    ai_feature = Column(String(100), nullable=False)
    ai_prediction = Column(Text)
    confidence_score = Column(Numeric(5, 2))
    officer_action = Column(String(50))
    officer_override = Column(Boolean, default=False)
    officer_reason = Column(Text)
    created_at = Column(DateTime, server_default=func.now())

    # "metadata" is reserved by SQLAlchemy, so we map it using another Python name.
    metadata_json = Column("metadata", JSON)