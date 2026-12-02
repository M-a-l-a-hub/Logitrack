# LogiTrack
**Smart Logistics & Delivery Management**

LogiTrack is a logistics platform for order management, parcel tracking and last-mile delivery.

## Architecture
- `apps/web`: React + Vite dashboard
- `apps/mobile`: Flutter courier application (starter directory)
- `services/api`: FastAPI REST API
- PostgreSQL database, optionally started with Docker Compose

## Quick start (API + database)
1. Copy `.env.example` to `.env`.
2. Start PostgreSQL: `docker compose up -d db`.
3. Create a Python virtual environment and install `services/api/requirements.txt`.
4. Run from `services/api`: `uvicorn app.main:app --reload`.

API docs: `http://localhost:8000/docs`.

## Quick start (web)
From `apps/web`: `npm install && npm run dev`.

## Development status
Initial monorepo scaffold. Authentication, production migrations, courier sync and deployment configuration remain to be implemented and tested.
