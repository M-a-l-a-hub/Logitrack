from sqlalchemy import DateTime, ForeignKey, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .database import Base

class Order(Base):
    __tablename__ = "orders"
    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    tracking_code: Mapped[str] = mapped_column(String(20), unique=True, index=True, nullable=False)
    customer_name: Mapped[str] = mapped_column(String(160), nullable=False)
    destination: Mapped[str] = mapped_column(String(240), nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    status: Mapped[str] = mapped_column(String(20), default="pending", index=True, nullable=False)
    created_at: Mapped[object] = mapped_column(DateTime(timezone=True), index=True, nullable=False)
    scans: Mapped[list["ScanEvent"]] = relationship(back_populates="order", cascade="all, delete-orphan")

class ScanEvent(Base):
    __tablename__ = "scan_events"
    id: Mapped[str] = mapped_column(String(64), primary_key=True)
    order_id: Mapped[str] = mapped_column(ForeignKey("orders.id", ondelete="CASCADE"), index=True, nullable=False)
    tracking_code: Mapped[str] = mapped_column(String(20), index=True, nullable=False)
    courier_name: Mapped[str] = mapped_column(String(160), nullable=False)
    event_type: Mapped[str] = mapped_column(String(40), default="parcel_scanned", nullable=False)
    scanned_at: Mapped[object] = mapped_column(DateTime(timezone=True), index=True, nullable=False)
    order: Mapped[Order] = relationship(back_populates="scans")
