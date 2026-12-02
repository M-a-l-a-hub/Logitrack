# LogiTrack
**Smart Logistics & Delivery Management**

LogiTrack is an MVP logistics platform for order management, parcel tracking and last-mile delivery.

## Live services
- Dashboard: https://logitrack-dashboard.onrender.com
- REST API: https://logitrack-api-db74.onrender.com
- API documentation: https://logitrack-api-db74.onrender.com/docs
- Health endpoint: https://logitrack-api-db74.onrender.com/health

## Architecture
- `apps/web`: React + Vite management dashboard
- `apps/mobile`: Flutter courier scanner with an offline SQLite queue
- `services/api`: FastAPI + SQLAlchemy REST API
- PostgreSQL database hosted on Neon

## Current MVP features
- Create and list customer orders.
- Generate unique parcel tracking references.
- Change order status: pending, in transit, delivered, cancelled.
- Dashboard counters from persisted database records.
- Courier QR/barcode scanning source for Flutter.
- Local scan queue and idempotent batch synchronization when connectivity returns.
- Scan history endpoint per order.

## API endpoints
- `GET /health`
- `GET /api/v1/dashboard`
- `GET /api/v1/orders`
- `POST /api/v1/orders`
- `PATCH /api/v1/orders/{order_id}/status?status=in_transit`
- `POST /api/v1/scans` (batch sync, up to 100 events)
- `GET /api/v1/orders/{order_id}/scans`

Interactive API documentation: `/docs`.

## Local development
1. Copy `.env.example` to `.env` and configure `DATABASE_URL`.
2. Start PostgreSQL with `docker compose up -d db`, or use a Neon connection string.
3. Install API dependencies: `pip install -r services/api/requirements.txt`.
4. Run the API from `services/api`: `uvicorn app.main:app --reload`.
5. Run the web dashboard from `apps/web`: `npm install && npm run dev`.
6. For the courier app, follow `apps/mobile/README.md`.

## Production readiness
This is an operational MVP, not yet a production-secure logistics platform. The current API does not enforce authentication or user roles. Before real customer or courier data is used, implement authentication/authorization, courier assignment, GPS tracking, delivery proof (photo/signature), database migrations, audit logging, rate limiting, backups and end-to-end tests. The Flutter source must also be generated, built and tested on physical Android/iOS devices.
