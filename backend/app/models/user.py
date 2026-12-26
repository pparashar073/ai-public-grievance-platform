from sqlalchemy import (
    Column,
    Integer,
    String,
    Boolean,
    DateTime,
    ForeignKey,
    func
)

from app.core.database import Base


class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, autoincrement=True)
    full_name = Column(String(100), nullable=False)
    email = Column(String(255), nullable=False, unique=True)
    mobile_number = Column(String(20), unique=True)
    password_hash = Column(String(255), nullable=False)
    role = Column(String(30), nullable=False)
    state = Column(String(100))
    preferred_language = Column(String(50))

    department_id = Column(
        Integer,
        ForeignKey("departments.id"),
        nullable=True
    )

    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(
        DateTime,
        server_default=func.now(),
        onupdate=func.now()
    )