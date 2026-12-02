# LogiTrack
**Smart Logistics & Delivery Management**

LogiTrack is a logistics platform for order management, parcel tracking and last-mile delivery.

## Architecture
- `apps/web`: React + Vite dashboard
- `apps/mobile`: Flutter courier application (starter directory)
- `services/api`: FastAPI REST API with SQLAlchemy
- PostgreSQL database on Neon; Docker Compose for local PostgreSQL

## Quick start (API + database)
1. Copy `.env.example` to `.env` and set `DATABASE_URL`.
2. Start local PostgreSQL with `docker compose up -d db`, or use a Neon connection string.
3. Create a Python virtual environment and install `services/api/requirements.txt`.
4. From `services/api`, run `uvicorn app.main:app --reload`.

API docs: `http://localhost:8000/docs`.

## Quick start (web)
From `apps/web`: `npm install && npm run dev`.
Set `VITE_API_URL` to the FastAPI base URL when building for deployment.

## Current implementation
- Persistent order storage in PostgreSQL (SQLite fallback for local development).
- Dashboard metrics, order listing, order creation and status updates.
- Initial database table is created automatically at API startup.

Authentication, courier management, QR/barcode scanning, delivery proof, offline mobile sync and versioned database migrations remain to be implemented.
