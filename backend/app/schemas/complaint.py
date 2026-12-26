from pydantic import BaseModel, ConfigDict


class ComplaintResponse(BaseModel):
    id: int
    complaint_number: str
    title: str
    description: str
    priority: str
    status: str
    department_id: int
    citizen_id: int

    model_config = ConfigDict(from_attributes=True)