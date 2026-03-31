# 🏠 HousingHub
**A Centralized Digital Communication System for Tenants and Landlords**

> University of Embu · School of Pure and Applied Science · SIT 326 Group Project  
> Team: **Tech Homes** | Lecturer: Dr. Victoria Mukami

---

## 📁 Project Structure

```
housinghub/
│
├── frontend/                       ← Flutter mobile app
│   ├── pubspec.yaml                  Dependencies
│   └── lib/
│       ├── main.dart                 App entry point
│       ├── utils/
│       │   └── constants.dart        Theme, colors, AppConstants
│       ├── models/
│       │   └── models.dart           Dart data models
│       ├── services/
│       │   ├── api_service.dart      HTTP calls to backend
│       │   └── auth_provider.dart    Auth state (Provider)
│       ├── widgets/
│       │   └── common_widgets.dart   Reusable widgets
│       └── screens/
│           ├── auth_screen.dart      Login & Register
│           ├── main_shell.dart       Bottom nav shell
│           ├── home_screen.dart      Dashboard
│           ├── request_detail_screen.dart  Requests list + detail + new
│           └── other_screens.dart    Payments, Tenants, Profile
│
└── backend/                        ← Python FastAPI + MySQL
    ├── main.py                       FastAPI app entry point
    ├── requirements.txt              Python dependencies
    ├── .env.example                  Environment variables template
    ├── database/
    │   ├── config.py                 App settings (Pydantic)
    │   ├── db.py                     SQLAlchemy engine + session
    │   └── setup.sql                 MySQL schema + demo seed data
    ├── models/
    │   └── models.py                 SQLAlchemy ORM models
    ├── schemas/
    │   └── schemas.py                Pydantic request/response schemas
    ├── middleware/
    │   └── auth.py                   JWT auth + role guards
    └── routers/
        ├── auth.py                   POST /register, /login, GET /me
        ├── requests.py               CRUD + respond + resolve
        ├── payments.py               Submit + confirm + dispute
        └── tenants_notifs.py         Tenants list + Notifications
```

---

## 🚀 Setup Guide

### Prerequisites
| Tool | Version |
|------|---------|
| Flutter | ≥ 3.10 |
| Dart | ≥ 3.0 |
| Python | ≥ 3.10 |
| MySQL | ≥ 8.0 |

---

### 1 — MySQL Database

```bash
# Log into MySQL
mysql -u root -p

# Run setup script
source backend/database/setup.sql
```

This creates the `housinghub` database, all tables, and optional demo users.

---

### 2 — Backend (Python / FastAPI)

```bash
cd backend

# Copy and fill environment file
cp .env.example .env
# Edit .env: set DB_PASSWORD and SECRET_KEY

# Create virtual environment
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Start server
uvicorn main:app --reload --port 8000
```

API runs at: **http://localhost:8000**  
Swagger docs: **http://localhost:8000/api/docs**

---

### 3 — Frontend (Flutter)

```bash
cd frontend

# Install dependencies
flutter pub get

# Run on connected device or emulator
flutter run

# Build APK for Android
flutter build apk --release

# Build for iOS
flutter build ios --release
```

> ⚠️ Update `AppConstants.baseUrl` in `lib/utils/constants.dart` to your server IP when testing on a physical device.

---

## 🔑 API Endpoints

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register new user |
| POST | `/api/auth/login` | Login, receive JWT |
| GET  | `/api/auth/me` | Get current user |

### Maintenance Requests
| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET  | `/api/requests` | Any | List requests (role-filtered) |
| POST | `/api/requests` | Tenant | File new request |
| PUT  | `/api/requests/{id}` | Tenant | Edit pending request |
| DELETE | `/api/requests/{id}` | Tenant | Delete request |
| POST | `/api/requests/{id}/respond` | Landlord | Send response |
| PATCH | `/api/requests/{id}/resolve` | Landlord | Mark resolved |

### Payments
| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET  | `/api/payments` | Any | List payments |
| POST | `/api/payments` | Tenant | Submit payment record |
| PATCH | `/api/payments/{id}/confirm` | Landlord | Confirm payment |
| PATCH | `/api/payments/{id}/dispute` | Landlord | Dispute payment |

### Tenants & Notifications
| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET  | `/api/tenants` | Landlord | List all tenants |
| GET  | `/api/tenants/{id}` | Landlord | Tenant detail + history |
| GET  | `/api/notifications` | Any | Get notifications |
| PATCH | `/api/notifications/read-all` | Any | Mark all as read |

---

## 🔐 Demo Accounts (after running setup.sql)

| Role | Email | Password |
|------|-------|----------|
| Landlord | john@landlord.com | test123 |
| Tenant | alice@tenant.com | test123 |
| Tenant | brian@tenant.com | test123 |
| Tenant | carol@tenant.com | test123 |

---

## 👥 Group Members

| Name | Registration No. |
|------|-----------------|
| Florence Kasembi | B141/27422/2023 |
| Eric Njogu | B141/27417/2023 |
| Collins Kibet | B141/27485/2023 |
| Samuel Kiburi | B141/28066/2023 |

**Unit:** SIT 326 — Group Project  
**Lecturer:** Dr. Victoria Mukami
