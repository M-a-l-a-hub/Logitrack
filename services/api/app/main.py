import os
from datetime import datetime, timezone
from uuid import uuid4

from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from .database import Base, engine, get_db
from .models import Order

app = FastAPI(
    title="LogiTrack API",
    description="REST API for orders, parcels and last-mile delivery.",
    version="0.2.0",
)

origins = [item.strip() for item in os.getenv("CORS_ORIGINS", "*").split(",") if item.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


class OrderCreate(BaseModel):
    customer_name: str = Field(min_length=2, max_length=160)
    destination: str = Field(min_length=2, max_length=240)
    description: str = Field(default="", max_length=1000)


class OrderRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    tracking_code: str
    customer_name: str
    destination: str
    description: str
    status: str
    created_at: datetime


@app.on_event("startup")
def initialize_database():
    # Initial MVP schema. Replace with Alembic migrations as the schema evolves.
    Base.metadata.create_all(bind=engine)


@app.get("/health")
def health():
    return {"status": "ok", "service": "logitrack-api"}


@app.get("/api/v1/dashboard")
def dashboard(db: Session = Depends(get_db)):
    total = db.scalar(select(func.count()).select_from(Order)) or 0
    delivered = db.scalar(select(func.count()).select_from(Order).where(Order.status == "delivered")) or 0
    in_transit = db.scalar(select(func.count()).select_from(Order).where(Order.status == "in_transit")) or 0
    pending = db.scalar(select(func.count()).select_from(Order).where(Order.status == "pending")) or 0
    return {
        "total_orders": total,
        "delivered": delivered,
        "in_transit": in_transit,
        "pending": pending,
        "delivery_rate": round(delivered / total * 100, 1) if total else 0,
    }


@app.get("/api/v1/orders", response_model=list[OrderRead])
def list_orders(db: Session = Depends(get_db)):
    return db.scalars(select(Order).order_by(Order.created_at.desc())).all()


@app.post("/api/v1/orders", status_code=201, response_model=OrderRead)
def create_order(payload: OrderCreate, db: Session = Depends(get_db)):
    order = Order(
        id=str(uuid4()),
        tracking_code=f"LG-{uuid4().hex[:8].upper()}",
        customer_name=payload.customer_name,
        destination=payload.destination,
        description=payload.description,
        status="pending",
        created_at=datetime.now(timezone.utc),
    )
    db.add(order)
    db.commit()
    db.refresh(order)
    return order


@app.patch("/api/v1/orders/{order_id}/status", response_model=OrderRead)
def update_order_status(order_id: str, status: str, db: Session = Depends(get_db)):
    allowed = {"pending", "in_transit", "delivered", "cancelled"}
    if status not in allowed:
        raise HTTPException(status_code=400, detail="Invalid order status")

    order = db.get(Order, order_id)
    if not order:
        raise HTTPException(status_code=404, detail="Order not found")

    order.status = status
    db.commit()
    db.refresh(order)
    return order
