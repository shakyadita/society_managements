# Surya Apartment — Backend API

Node.js + Express + MongoDB (Mongoose) backend for the **Surya Apartment Maintenance
Management System** Flutter app (Admin + Owner portals).

## 1. Setup

```bash
cd society-backend
npm install
cp .env.example .env
```

Edit `.env`:
- `MONGO_URI` — point at your MongoDB (local `mongodb://127.0.0.1:27017/surya_apartment`
  or an Atlas connection string).
- `JWT_SECRET` — replace with a long random string.
- `DEFAULT_ADMIN_EMAIL` / `DEFAULT_ADMIN_PASSWORD` — the first admin account.

Create the first admin account:

```bash
npm run seed:admin
```

Run the server:

```bash
npm run dev      # nodemon, auto-restart
npm start        # plain node
```

The API listens on `http://127.0.0.1:5001` by default — matching the `baseUrl` already
hardcoded in the Flutter app's `api_service.dart`. No frontend changes needed for basic
login/dashboard calls.

## 2. Auth model

Two separate Mongo collections — `Admin` and `Owner` — share **one login endpoint**.
`POST /api/login` checks the Admin collection first, then Owner, and returns a JWT plus
a `role` field (`"admin"` or `"owner"`) so the Flutter app can route to the correct
dashboard. This matches `ApiService.login()`'s existing comment about receiving a role.

Owners are created by the admin (via **Owners → Add New Society Owner**) with a default
password equal to their phone number — they should change it after first login (add a
`PUT /api/owner/profile` change-password endpoint if you want that flow; not included by
default).

Every protected route expects:
```
Authorization: Bearer <token>
```

## 3. Full route reference

### Auth
| Method | Route          | Access        | Notes |
|--------|----------------|---------------|-------|
| POST   | `/api/login`   | Public        | `{ email, password }` → `{ success, token, user: {..., role} }`. Matches `ApiService.login()` exactly. |
| GET    | `/api/me`      | Private       | Current admin or owner profile. |

### Admin dashboard
| Method | Route                  | Access | Notes |
|--------|-------------------------|--------|-------|
| GET    | `/api/dashboard-stats`  | Admin  | `{ success, data: { totalFlats, totalOwners, totalCollection, pendingAmount } }`. Matches `ApiService.getDashboardStats()` exactly. |

### Owners (admin-managed)
| Method | Route             | Access | Notes |
|--------|--------------------|--------|-------|
| GET    | `/api/owners`      | Admin  | List all owners. |
| GET    | `/api/owners/:id`  | Admin  | Single owner. |
| POST   | `/api/owners`      | Admin  | `{ name, flat, phone, email?, password? }` — matches "Add New Society Owner" form. |
| PUT    | `/api/owners/:id`  | Admin  | Update name/flat/phone/isActive. |
| DELETE | `/api/owners/:id`  | Admin  | Remove an owner. |

### Monthly expenses
| Method | Route               | Access | Notes |
|--------|----------------------|--------|-------|
| GET    | `/api/expenses`      | Admin  | List expenses. |
| POST   | `/api/expenses`      | Admin  | `{ description, amount }` — matches "Add Monthly Society Expense" form. |
| DELETE | `/api/expenses/:id`  | Admin  | Remove an expense. |

### Bills
| Method | Route                     | Access | Notes |
|--------|----------------------------|--------|-------|
| GET    | `/api/bills`               | Admin  | List all bills (optionally `?ownerId=`). |
| POST   | `/api/bills/generate`      | Admin  | `{ billMonthYear, amount, dueDate? }` — matches "Generate Monthly Maintenance Bills" form; broadcasts one bill per active owner. |
| PUT    | `/api/bills/:id/mark-paid` | Admin  | Manually mark a bill paid. |

### Payments
| Method | Route            | Access | Notes |
|--------|-------------------|--------|-------|
| GET    | `/api/payments`   | Admin  | List all payments. |
| POST   | `/api/payments`   | Admin  | `{ billId, amount, method?, transactionId? }` — records payment & marks bill paid. |

### Notices
| Method | Route             | Access        | Notes |
|--------|--------------------|---------------|-------|
| GET    | `/api/notices`     | Admin + Owner | List notices. |
| POST   | `/api/notices`     | Admin         | `{ title?, message }` — matches "Publish Society Notice" form. |
| DELETE | `/api/notices/:id` | Admin         | Remove a notice. |

### Complaints
| Method | Route                | Access        | Notes |
|--------|------------------------|---------------|-------|
| GET    | `/api/complaints`     | Admin + Owner | Admin sees all; owner sees only their own. Matches `ApiService.getComplaints()`. |
| POST   | `/api/complaints`     | Admin + Owner | `{ title, description, flat_no }` — matches `ApiService.addComplaint()` / "Add Complaint" dialog. |
| PUT    | `/api/complaints/:id` | Admin         | `{ status }` — one of `Pending`, `In Progress`, `Resolved`. |
| DELETE | `/api/complaints/:id` | Admin         | Remove a complaint. |

### Owner self-service (Owner Dashboard drawer)
| Method | Route                   | Access | Notes |
|--------|--------------------------|--------|-------|
| GET    | `/api/owner/profile`     | Owner  | "My Profile". |
| GET    | `/api/owner/bills`       | Owner  | "My Bills" / "Download Bill" (returns full bill records; wire up PDF generation separately if needed). |
| GET    | `/api/owner/payments`    | Owner  | "Payment History". |
| GET    | `/api/owner/notices`     | Owner  | "Society Notices". |
| GET    | `/api/owner/complaints`  | Owner  | "Complaints" (own complaints only). |
| POST   | `/api/owner/complaints`  | Owner  | Submit a complaint as the logged-in owner. |

## 4. Project structure

```
society-backend/
├── config/db.js              MongoDB connection
├── models/                   Mongoose schemas (Admin, Owner, Expense, Bill, Payment, Notice, Complaint)
├── middleware/
│   ├── authMiddleware.js     JWT verification + role guards (protect, adminOnly, ownerOnly)
│   └── errorMiddleware.js    404 + centralized error handler
├── controllers/               Business logic per resource
├── routes/                    Express routers per resource
├── utils/
│   ├── generateToken.js      JWT signing helper
│   └── seedAdmin.js          One-time admin account seeder
├── server.js                  App entry point
├── .env.example
└── package.json
```

## 5. Notes on things not in the extracted frontend

Your uploaded `lib.rar` had 3 files that failed to extract due to archive corruption:
`main.dart`, `auth_service.dart`, `owner_login_screen.dart`. The backend above was
designed to be compatible with what those files almost certainly do (app entry point,
token storage helper, and a second login screen) but you may need to adjust field names
if your actual `owner_login_screen.dart` posts to a different endpoint/shape than
`/api/login`. If it does, just point it at `/api/login` too — it already returns
`role: "owner"` for owner accounts.

Also, `complaints_screen.dart` calls `ApiService.getComplaints()` and
`ApiService.addComplaint()` as **static** methods, which weren't present in the
`api_service.dart` that did extract (it only had `login` and `getDashboardStats` as
instance methods). You'll need to add those two methods to your real `api_service.dart`
— they should call `GET /api/complaints` and `POST /api/complaints` as documented above.
