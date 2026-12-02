from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from datetime import datetime, timezone
from uuid import uuid4

app = FastAPI(
    title="LogiTrack API",
    description="REST API for orders, parcels and last-mile delivery.",
    version="0.1.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:5173"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class OrderCreate(BaseModel):
    customer_name: str
    destination: str
    description: str = ""

# Temporary in-memory store for the first scaffold.
# Replace with SQLAlchemy repositories and Alembic migrations before production.
orders: list[dict] = []

@app.get("/health")
def health():
    return {"status": "ok", "service": "logitrack-api"}

@app.get("/api/v1/dashboard")
def dashboard():
    total = len(orders)
    delivered = sum(order["status"] == "delivered" for order in orders)
    in_transit = sum(order["status"] == "in_transit" for order in orders)
    pending = sum(order["status"] == "pending" for order in orders)
    return {
        "total_orders": total,
        "delivered": delivered,
        "in_transit": in_transit,
        "pending": pending,
        "delivery_rate": round(delivered / total * 100, 1) if total else 0,
    }

@app.get("/api/v1/orders")
def list_orders():
    return orders

@app.post("/api/v1/orders", status_code=201)
def create_order(payload: OrderCreate):
    order = {
        "id": str(uuid4()),
        "tracking_code": f"LG-{uuid4().hex[:8].upper()}",
        "customer_name": payload.customer_name,
        "destination": payload.destination,
        "description": payload.description,
        "status": "pending",
        "created_at": datetime.now(timezone.utc).isoformat(),
    }
    orders.insert(0, order)
    return order

@app.patch("/api/v1/orders/{order_id}/status")
def update_order_status(order_id: str, status: str):
    allowed = {"pending", "in_transit", "delivered", "cancelled"}
    if status not in allowed:
        from fastapi import HTTPException
        raise HTTPException(status_code=400, detail="Invalid order status")
    from fastapi import HTTPException
    for order in orders:
        if order["id"] == order_id:
            order["status"] = status
            return order
    raise HTTPException(status_code=404, detail="Order not found")
