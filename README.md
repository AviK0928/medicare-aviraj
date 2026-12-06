# MediCare — Smart Hospital & Pharmacy Management System

[![Backend CI](https://github.com/AviK0928/medicare-aviraj/actions/workflows/backend.yaml/badge.svg)](https://github.com/AviK0928/medicare-aviraj/actions/workflows/backend.yaml)
[![Frontend CI](https://github.com/AviK0928/medicare-aviraj/actions/workflows/frontend.yaml/badge.svg)](https://github.com/AviK0928/medicare-aviraj/actions/workflows/frontend.yaml)
[![DB dump](https://github.com/AviK0928/medicare-aviraj/actions/workflows/db-dump.yaml/badge.svg)](https://github.com/AviK0928/medicare-aviraj/actions/workflows/db-dump.yaml)

A hospital and pharmacy app with four roles. Patients find doctors, book slots, get prescriptions and order medicines. Doctors run their daily queue and write prescriptions. Pharmacists manage stock and orders. Admins see the whole hospital on a live dashboard.

**Demo video:** https://www.youtube.com/watch?v=QT4oiCZKumM

## Tech choices

| Layer | Choice | Version |
|---|---|---|
| Frontend | Flutter (web, Chrome) | Flutter 3.50.1, Dart 3.14 |
| Backend | Java + Spring Boot | Java 21 (Temurin), Spring Boot 3.5.16 |
| Database | PostgreSQL | 15 |

- **Backend:** Spring Web, Spring Security with JWT (jjwt 0.12), Spring Data JPA, Bean Validation, Lombok, springdoc-openapi (Swagger UI)
- **Frontend:** dio, go_router, provider, flutter_secure_storage, shared_preferences, fl_chart, intl, pdf + printing
- **Database:** the schema lives in `database/schema.sql` and Hibernate only validates it (`ddl-auto: validate`). Native Postgres enums for statuses and roles, JSONB for doctor timings, pgcrypto for seeded password hashes.

Flutter covers web and mobile from one codebase. Spring Boot and PostgreSQL are what I use day to day, and Postgres partial unique indexes handle the double-booking rule cleanly.

## Screenshots

| | |
|---|---|
| ![Login](docs/screenshots/01-login.png) Login | ![Patient dashboard](docs/screenshots/02-patient-dashboard.png) Patient dashboard |
| ![Doctor search](docs/screenshots/03-doctor-search.png) Doctor search | ![Booking](docs/screenshots/04-booking.png) Slot booking |
| ![Doctor queue](docs/screenshots/05-doctor-queue.png) Doctor's queue | ![Prescription editor](docs/screenshots/06-rx-editor.png) Prescription editor |
| ![Cart](docs/screenshots/07-pharmacy-cart.png) Cart from a prescription | ![Pharmacist medicines](docs/screenshots/08-pharmacist-medicines.png) Low-stock medicines |
| ![Admin dashboard](docs/screenshots/09-admin-dashboard.png) Admin dashboard | <img src="docs/screenshots/10-mobile.png" width="260" alt="Mobile"> Mobile layout |

## Setup (about 10 minutes)

**You need:** Docker (or PostgreSQL 15+), JDK 21, Flutter 3.50+ and Chrome.

| Service | Port |
|---|---|
| PostgreSQL (Docker) | 5433 |
| Backend API | 8080 (base path `/api`, Swagger at `/swagger-ui.html`) |
| Flutter web | random localhost port (CORS allows any `localhost` port) |

### 1. Database (pick one)

**A. Docker with fresh seed data** (dates relative to today)
```bash
docker compose up -d
```

**B. Restore the dump into your own PostgreSQL**
```bash
createdb -U postgres medicare
psql -U postgres -d medicare -f database/medicare_dump.sql
```
Then set `DB_URL=jdbc:postgresql://localhost:5432/medicare` in `.env` (step 2).

**B with Docker** (restore the dump into the container)
```bash
docker compose up -d
docker exec medicare-db psql -U postgres -d postgres -c "DROP DATABASE medicare WITH (FORCE);" -c "CREATE DATABASE medicare;"
docker exec -i medicare-db psql -U postgres -d medicare -v ON_ERROR_STOP=1 -q < database/medicare_dump.sql
```

### 2. Backend
```bash
cp .env.example .env
openssl rand -base64 48   # paste the output as JWT_SECRET in .env
cd backend
./mvnw spring-boot:run
```

| Variable | Default | Notes |
|---|---|---|
| `DB_URL` | `jdbc:postgresql://localhost:5433/medicare` | |
| `DB_USER` / `DB_PASSWORD` | `postgres` / `postgres` | |
| `JWT_SECRET` | none, required | base64, at least 32 bytes |
| `CORS_ORIGINS` | `http://localhost:[*]` | |

### 3. Frontend
```bash
cd frontend
flutter pub get
flutter run -d chrome
```
For a different API address: `flutter run -d chrome --dart-define=API_URL=http://host:8080/api`

### Tests
```bash
cd backend && ./mvnw verify     # needs the seeded database on port 5433
cd frontend && flutter test
```
## Run everything with Docker
Needs only Docker. Set `JWT_SECRET` in `.env` first (see Backend above).
```bash
docker compose --profile app up -d --build
```
Open http://localhost:8081. The API and Swagger are on http://localhost:8080.
`docker compose up -d` without the profile still starts only the database.
Stop with `docker compose --profile app down` (add `-v` to reset the data).

## Demo logins

| Role | Email | Password |
|---|---|---|
| Patient | priya@medicare.in | patient123 |
| Doctor | dr.rao@medicare.in | doctor123 |
| Pharmacist | pharma@medicare.in | pharma123 |
| Admin | admin@medicare.in | admin123 |

The seed also has 5 more doctors (`doctor123`) and 5 more patients (`patient123`). On the login screen, pick the matching role before signing in.

## About the dates in the dump

`database/medicare_dump.sql` was taken on **5 Dec 2026**, so its dates are fixed to that day.

- If you restore it later, the "today" appointments from the seed show up as past visits, Dr. Rao's queue is empty for your current date, and the 7-day charts may look sparse.
- Everything still works with new data: search, booking, prescriptions, orders, lab tests and dashboards all use the current date.
- For data that lines up with today, use option A (`docker compose up -d`). It builds the database from `schema.sql` and `seed.sql`, and the seed's dates are relative to `CURRENT_DATE`. The logins are the same.

## Folder structure
```
.
├── backend/                  Spring Boot API, package-by-feature
│   └── src/main/java/com/medicare/
│       ├── auth/  user/  admin/  doctor/  patient/
│       ├── appointment/  prescription/  pharmacy/  order/  lab/
│       └── dashboard/  common/  config/
├── frontend/                 Flutter web app
│   └── lib/
│       ├── core/             API client, auth, router, theme, shared widgets, PDF helpers
│       └── features/         auth, doctors, appointments, prescriptions,
│                             pharmacy, lab, dashboard, users
├── database/
│   ├── schema.sql            tables, enums, indexes, constraints
│   ├── seed.sql              demo data (dates relative to CURRENT_DATE)
│   └── medicare_dump.sql     full dump: schema + data
├── docs/
│   ├── MediCare.postman_collection.json
│   └── screenshots/
├── .github/workflows/        backend, frontend and db-dump CI
├── docker-compose.yml
└── .env.example
```

## Features

**Patient**
- Dashboard with upcoming appointments, active prescriptions, ready lab reports, monthly medicine spend and the next appointment
- Doctor search by name, specialization or symptom, with filters for fee, rating, experience and availability, plus sorting
- Live slots: book, reschedule and cancel
- Prescriptions with PDF download, and one-click "order these medicines"
- Pharmacy: browse, filter by category, cart (kept per user), place and cancel orders
- Lab tests: book, track status and download the report PDF
- Profile: name, phone, medical details, change password
- Rate a doctor (1 to 5 stars, optional comment) after a completed visit, once per doctor. The doctor's rating becomes the average of their reviews.

**Doctor**
- Dashboard with today's numbers and a 7-day chart
- Daily queue: mark visits Completed or No-show
- Write and edit prescriptions, and order lab tests for their own patients
- Edit timings, fee and specialization

**Pharmacist**
- Dashboard with low-stock, out-of-stock, expired and pending-order counts
- Medicine add, edit and delete (soft delete), with a low-stock filter and badges
- Order fulfilment: Pending → Delivered or Cancelled

**Admin**
- KPIs, appointments bar chart, patients-by-department donut, revenue line chart
- Tables: latest appointments, low-stock medicines, recent registrations
- CSV export of appointments for a date range
- Add, edit, activate and deactivate doctors and patients
- All appointments, prescriptions, orders and lab bookings, with lab status updates

**Everywhere:** JWT login with role-based access, paginated lists, inline form errors, toasts, loading, empty and error states, a 404 page, and a responsive layout (side rail on wide screens, bottom bar on narrow ones).

## Business rules and edge cases

| Rule | How it is enforced |
|---|---|
| No double booking | Partial unique index on (doctor, date, slot) for non-cancelled visits, plus a service check. A clash returns 409 "Slot already booked". |
| A patient can't hold two visits at the same time | Partial unique index on (patient, date, slot) |
| No past slots, weekly offs or slots outside working hours | Rejected with 400 |
| Completed visits are final | They can't be cancelled or rescheduled |
| Stock never goes negative | One atomic `UPDATE … WHERE stock >= qty` per item inside a transaction. Asking for more than is left fails with "Only X left". Nothing is silently capped. Cancelling an order puts the stock back. |
| Expired medicines | Can't be ordered or prescribed. The pharmacist sees an Expired badge. |
| Only patients with a completed visit can review | Reviewing a doctor without a completed visit returns 400. One review per patient per doctor; a second one returns 409. The doctor row is locked while a review is saved, so two requests at once can't create a duplicate. The doctor's rating is recalculated as the average of their reviews. |
| Users only see their own data | Every query is scoped to the user in the JWT. `@PreAuthorize` per role. Proper 401 and 403 responses. |
| Unique email, valid phone | Database constraints plus validation in the app and the API |
| Unavailable or inactive doctors | Hidden from search. New bookings and reschedules with them are rejected. |
| Lists and search | Every list is paginated (10 per page). Search is case-insensitive and matches part of a word. |

**Edge cases from the brief**
- **Two patients booking the same slot at the same moment:** the unique index decides. The first request wins and the second gets 409 "Slot already booked".
- **Doctor deactivated after a booking:** they disappear from search and can't be booked. Existing appointments stay in history and can still be cancelled. Their login and any open session stop working straight away.
- **Deleting a medicine that is in a prescription:** medicines are soft-deleted (`is_active = false`), so old prescriptions and orders still show them.
- **Account deletion vs appointment history:** accounts are never hard-deleted. Deactivating one keeps every appointment, prescription and order.

## Design decisions
- **Date chips instead of a calendar:** booking shows a strip of the next 14 days. It's faster to scan than a calendar and only shows days that can actually be booked.
- **Cart kept per user:** it's saved in the browser for each user and survives logout.
- **Ordering from a prescription replaces the cart**, after asking first.
- **Early sample collection:** a lab sample can be marked collected before the booked date (walk-in or emergency). The actual collection and report dates are stored and printed on the report.
- **Prescription PDF has no prices.** Amounts in the app use ₹.

## Limitations
- Built and tested for web (Chrome). Android and iOS builds weren't set up.
- No real payments, email or SMS (out of scope in the brief).
- No password reset. Signed-in users can change their password in Profile.
- Lab reports are generated PDFs, not uploaded files.
- The JWT is valid for 24 hours, with no refresh token.
- Single time zone (Asia/Kolkata).
- Dates in the dump are fixed to 5 Dec 2026 (see above).

## API
- Swagger UI: http://localhost:8080/swagger-ui.html
- Postman collection: `docs/MediCare.postman_collection.json`