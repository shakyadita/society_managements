# Society Management System - User Manual

## 1. Project Overview

This repository contains a Flutter frontend app (`society_management_system/`) and a Node.js backend API (`society-backend/`). The application is designed for society maintenance management with separate Admin and Owner flows.

- Admin portal: manage owners, expenses, bills, payments, notices, and complaints.
- Owner portal: view profile, bills, payment history, notices, and submit complaints.

> Screenshot placeholder:
> - ![Screenshot: App splash screen](screenshots/splash_screen.png)

---

## 2. Installation & Setup

### 2.1 Frontend (Flutter App)

1. Open `society_management_system/` in a Flutter-capable IDE.
2. Ensure Flutter SDK is installed and available.
3. Run:
   - `flutter pub get`
   - `flutter run`

### 2.2 Backend (Node.js API)

1. Open `society-backend/`.
2. Install dependencies:
   - `npm install`
3. Create `.env` file from `.env.example` and configure:
   - `MONGO_URI`
   - `JWT_SECRET`
   - `DEFAULT_ADMIN_EMAIL`
   - `DEFAULT_ADMIN_PASSWORD`
4. Create the first admin account:
   - `npm run seed:admin`
5. Start the server:
   - `npm run dev` (recommended)
   - or `npm start`

---

## 3. Architecture Summary

### 3.1 Frontend (`society_management_system/lib`)

- `main.dart` - app entry point.
- `splash_screen.dart` - loading splash screen displayed for 3 seconds.
- `login_screen.dart` - admin login screen with "Save Login Details" feature.
- `owner_login_screen.dart` - owner portal login screen.
- `dashboard_screen.dart` - admin dashboard with navigation and management sections.
- `owner_dashboard_screen.dart` - owner dashboard with drawer navigation.
- `owners_screen.dart` - owner listing screen with sample data.
- `api_service.dart` - API helper for login, dashboard stats, owner creation, expense creation, and bill generation.

### 3.2 Backend (`society-backend/`)

- `server.js` - API server entry point with middleware, routes, and database connect.
- `routes/` - Express route files for each resource.
- `controllers/` - business logic handlers for auth, dashboard stats, owners, bills, expenses, payments, notices, complaints.
- `middleware/authMiddleware.js` - JWT protection and role guards.
- `utils/generateToken.js` - JWT generation helper.
- `utils/seedAdmin.js` - initial admin account seeder.

---

## 4. Module Descriptions

### 4.1 `main.dart`

- Launches `SocietyManagementApp`.
- Sets app title to `Surya Apartment`.
- Starts with `SplashScreen`.

### 4.2 `splash_screen.dart`

- Shows an apartment icon, app name, and loading indicator.
- Transitions to `LoginScreen` after 3 seconds.

> Screenshot placeholder:
> - ![Screenshot: Splash screen](screenshots/splash_screen_2.png)

### 4.3 `login_screen.dart`

- Admin login screen.
- Accepts username/email and password.
- Supports "Save Login Details" with `SharedPreferences`.
- On successful login, navigates to `DashboardScreen`.
- Includes a button to open `OwnerLoginScreen`.

> Screenshot placeholder:
> - ![Screenshot: Admin login screen](screenshots/admin_login_screen.png)

### 4.4 `owner_login_screen.dart`

- Owner login screen uses the same backend `/api/login` endpoint.
- Accepts email or flat number plus password.
- If login is successful, navigates to `OwnerDashboardScreen`.
- Also includes a back button to admin login.

> Screenshot placeholder:
> - ![Screenshot: Owner login screen](screenshots/owner_login_screen.png)

### 4.5 `dashboard_screen.dart`

- Main admin interface with left sidebar navigation.
- Sections:
  - Dashboard (summary cards)
  - Owners
  - Monthly Expense
  - Generate Bills
  - Notices
- Supports logout to admin login.
- The dashboard also displays dynamic cards for totals and details.

> Screenshot placeholder:
> - ![Screenshot: Admin dashboard screen](screenshots/admin_dashboard_screen.png)

### 4.6 `owners_screen.dart`

- Displays a list of owners.
- Sample owner entries are present.
- Navigation to `OwnerDashboardScreen` when an owner is selected.

> Screenshot placeholder:
> - ![Screenshot: Owners list screen](screenshots/owners_list_screen.png)

### 4.7 `owner_dashboard_screen.dart`

- Owner portal interface with drawer navigation.
- Sections:
  - Home
  - My Profile
  - My Bills
  - Payment History
  - Download Bill
  - Notices
  - Complaints
- Fetches owner profile data from backend using token auth.
- Drawer logout returns to `OwnerLoginScreen`.

> Screenshot placeholder:
> - ![Screenshot: Owner dashboard screen](screenshots/owner_dashboard_screen.png)

### 4.8 `api_service.dart`

- Provides backend request methods.
- `login(email, password)` calls `/api/login`.
- `getDashboardStats()` calls `/api/dashboard-stats`.
- `addOwner(...)` calls `/api/owners`.
- `addExpense(...)` calls `/api/expenses`.
- `generateBill(...)` calls `/api/bills`.

> Notes:
> - These methods do not currently include owner complaint API calls in the extracted file.

---

## 5. Backend API Modules

### 5.1 `server.js`

- Registers global middleware: `helmet`, `cors`, `express.json`, `express.urlencoded`, `morgan`.
- Mounts all API routers.
- Connects to the database and starts the Express server.
- Default API base path: `/api`.

### 5.2 `middleware/authMiddleware.js`

- `protect` middleware: validates `Authorization: Bearer <token>`.
- Attaches `req.user` and `req.profile`.
- `adminOnly` middleware restricts access to admins.
- `ownerOnly` middleware restricts access to owners.

### 5.3 `routes/`

- `authRoutes.js` - login and profile.
- `dashboardRoutes.js` - admin dashboard summary.
- `ownerRoutes.js` - admin owner management.
- `expenseRoutes.js` - admin expense management.
- `billRoutes.js` - admin bill list and generation.
- `paymentRoutes.js` - admin payment management.
- `noticeRoutes.js` - notices read/publish/delete.
- `complaintRoutes.js` - complaint management.
- `ownerSelfRoutes.js` - owner-only self-service routes.

### 5.4 `controllers/`

- `authController.js` - unified login for admin + owner, `/api/me` profile.
- `dashboardController.js` - admin dashboard stats.
- `ownerController.js` - list owners, add owner.
- `expenseController.js` - get/add/delete expense.
- `billController.js` - list bills, generate bills, owner bills, mark paid.
- `paymentController.js` - list payments, record payment, owner payment history.
- `noticeController.js` - list notices, add notice, delete notice.
- `complaintController.js` - list complaints, add complaint, update status, delete complaint.

---

## 6. API Endpoint Reference

### 6.1 Authentication

- `POST /api/login`
  - Body: `{ email, password }` or `{ flatNumber, password }`
  - Returns: `{ success, token, user }`

- `GET /api/me`
  - Requires `Authorization: Bearer <token>`
  - Returns current user profile.

### 6.2 Dashboard

- `GET /api/dashboard-stats`
  - Admin only
  - Returns totals: flats, owners, collection, pending amount.

### 6.3 Owners

- `GET /api/owners`
  - Admin only
  - List all owners.

- `POST /api/owners`
  - Admin only
  - Body: `{ name, email, phone, flatNumber, password }`

### 6.4 Expenses

- `GET /api/expenses`
  - Admin only

- `POST /api/expenses`
  - Admin only
  - Body: `{ description, amount, date }`

- `DELETE /api/expenses/:id`
  - Admin only

### 6.5 Bills

- `GET /api/bills`
  - Admin only
  - Optional query: `?ownerId=`.

- `POST /api/bills/generate`
  - Admin only
  - Body: `{ billMonthYear, amount, dueDate? }`

- `PUT /api/bills/:id/mark-paid`
  - Admin only

- `GET /api/owner/bills`
  - Owner only

### 6.6 Payments

- `GET /api/payments`
  - Admin only

- `POST /api/payments`
  - Admin only
  - Body: `{ billId, amount, method?, transactionId? }`

- `GET /api/owner/payments`
  - Owner only

### 6.7 Notices

- `GET /api/notices`
  - Admin or Owner

- `POST /api/notices`
  - Admin only
  - Body: `{ title?, message }`

- `DELETE /api/notices/:id`
  - Admin only

### 6.8 Complaints

- `GET /api/complaints`
  - Admin sees all, owner sees own complaints.

- `POST /api/complaints`
  - Admin or Owner
  - Body: `{ title, description, flat_no }`

- `PUT /api/complaints/:id`
  - Admin only
  - Body: `{ status }`

- `DELETE /api/complaints/:id`
  - Admin only

- `GET /api/owner/complaints`
  - Owner only

---

## 7. User Flows

### 7.1 Admin Flow

1. Open app and wait for splash screen.
2. Log in from `LoginScreen`.
3. Access `DashboardScreen` to view summary stats.
4. Use sidebar to manage:
   - Owners
   - Monthly expenses
   - Bill generation
   - Notices
5. Log out to return to admin login.

### 7.2 Owner Flow

1. Open Admin login screen.
2. Tap `Login as Owner`.
3. Enter email or flat number and password.
4. Access `OwnerDashboardScreen`.
5. Use drawer menu to view profile, bills, payments, notices, complaints.
6. Log out to return to owner login.

---

## 8. Notes & Known Details

- The owner login screen maps the input field to `email` in backend requests, but the server also supports flat number login.
- `ApiService` currently uses hardcoded backend URL `http://127.0.0.1:5001/api`.
- The admin dashboard front-end currently updates owners and totals locally in-memory; further backend wiring may be needed for persistence.
- Screenshots should be added later in `screenshots/` and linked from this document.

## 9. Screenshot Placeholders

Add actual screenshots to the following paths when available:

- `screenshots/splash_screen.png`
- `screenshots/admin_login_screen.png`
- `screenshots/owner_login_screen.png`
- `screenshots/admin_dashboard_screen.png`
- `screenshots/admin_owners_section.png`
- `screenshots/admin_expense_section.png`
- `screenshots/admin_generate_bills_screen.png`
- `screenshots/admin_notices_screen.png`
- `screenshots/owner_dashboard_screen.png`
- `screenshots/owner_profile_screen.png`
- `screenshots/owner_bills_screen.png`
- `screenshots/owner_complaints_screen.png`

---

## 10. File Locations

- Frontend: `society_management_system/lib/`
- Backend: `society-backend/`
- Entry points: `society_management_system/lib/main.dart`, `society-backend/server.js`

---

## 11. Future Improvements

- Add persistent login and token storage for admin and owner users.
- Add actual backend calls for owner dashboard screens.
- Add complaint submission form and real payment/bill views.
- Add admin edit/delete screens for owners, expenses, bills, notices, and complaints.
- Add PDF bill generation and file download support.
