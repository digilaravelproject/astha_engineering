# Asta Engineering App — API Tracking Sheet

**base_url:** `https://terrific-lemonchiffon-dragonfly-40.hostingersite.com/api`  
**Postman Collection File:** `documents/api/asta_engineering_postman_collection.json` (Updated from latest `Asta-Engineering-New.postman_collection (2).json`)

---

## ✅ Integrated APIs — Copy-paste ready for Google Sheet

| # | Module | Functionality | API Endpoint | Method | App Developer | Comment |
|---|--------|--------------|-------------|--------|--------------|---------|
| 1 | Auth (Common) | Login | `/auth/login` | POST | ✅ Done | Admin / Officer / Customer — same endpoint, `account_type` param se differentiate |
| 2 | Auth (Common) | Get Logged-in User Profile | `/me` | GET | ✅ Done | Returns user info + role |
| 3 | Auth (Common) | Logout | `/admin/auth/logout` | POST | ✅ Done | Clears token from secure storage |
| 4 | Auth (Admin) | Admin Signup / Register | `/admin/auth/signup` | POST | ✅ Done | Multipart form-data |
| 5 | Auth (Common) | Forgot Password | `/admin/auth/forgot-password` | POST | ✅ Done | Sends OTP to email |
| 6 | Auth (Common) | Verify OTP (Password Reset) | `/admin/auth/password/verify-otp` | POST | ✅ Done | Returns reset token |
| 7 | Auth (Common) | Resend OTP (Password Reset) | `/admin/auth/password/resend-otp` | POST | ✅ Done | |
| 8 | Auth (Common) | Reset Password | `/admin/auth/password/reset` | POST | ✅ Done | Uses reset token from OTP verify |
| 9 | Auth (Common) | Email Login (send OTP) | `/admin/auth/email-login` | POST | ✅ Done | Passwordless login |
| 10 | Auth (Common) | Email Login — Verify OTP | `/admin/auth/email-login/verify-otp` | POST | ✅ Done | |
| 11 | Auth (Common) | Email Login — Resend OTP | `/admin/auth/email-login/resend-otp` | POST | ✅ Done | |
| 12 | Utility | Get Indian States List | `/states` | GET | ✅ Done | Used in Add/Edit Site form |
| 13 | Notifications (Common) | Get All Notifications | `/notifications` | GET | ✅ Done | Admin + Officer + Customer — same endpoint |
| 14 | Notifications (Common) | Get Notification Details | `/notifications/{id}` | GET | ✅ Done | Auto-fetched on detail screen open |
| 15 | Notifications (Common) | Mark Notification as Read | `/notifications/{id}/read` | POST | ✅ Done | Auto-triggered on detail screen open (no manual button) |
| 16 | Notifications (Common) | Mark All Notifications as Read | `/notifications/read-all` | POST | ✅ Done | Bulk read |
| 17 | Admin — Profile | Get Admin Profile | `/admin/profile` | GET | ✅ Done | Common profile endpoint |
| 18 | Admin — Profile | Update Admin Profile | `/admin/profile` | POST/PATCH | ✅ Done | Multipart (with optional logo) |
| 19 | Admin — Profile | Change Admin Password | `/admin/password` | POST | ✅ Done | Common password change |
| 20 | Admin — Officers | List Inspection Officers | `/admin/staff` | GET | ✅ Done | Paginated, `role=inspector` param |
| 21 | Admin — Officers | Search Officers | `/admin/staff/search` | GET | ✅ Done | `?q=` query param |
| 22 | Admin — Officers | Get Officer Details | `/admin/staff/{id}` | GET | ✅ Done | |
| 23 | Admin — Officers | Add Officer | `/admin/staff` | POST | ✅ Done | Multipart with profile image |
| 24 | Admin — Officers | Update Officer | `/admin/staff/{id}` | PATCH | ✅ Done | |
| 25 | Admin — Officers | Update Officer Profile Image | `/admin/staff/{id}` | POST | ✅ Done | Multipart `_method=PATCH` |
| 26 | Admin — Officers | Delete Officer | `/admin/staff/{id}` | DELETE | ✅ Done | |
| 27 | Admin — Customers | List Customers | `/admin/customers` | GET | ✅ Done | Paginated |
| 28 | Admin — Customers | Search Customers | `/admin/customers/search` | GET | ✅ Done | `?q=` query param |
| 29 | Admin — Customers | Get Customer Details | `/admin/customers/{id}` | GET | ✅ Done | |
| 30 | Admin — Customers | Add Customer | `/admin/customers` | POST | ✅ Done | Multipart with optional logo |
| 31 | Admin — Customers | Update Customer | `/admin/customers/{id}` | PATCH | ✅ Done | |
| 32 | Admin — Customers | Delete Customer | `/admin/customers/{id}` | DELETE | ✅ Done | |
| 33 | Admin — Customers | Get Customer Sites | `/admin/sites` | GET | ✅ Done | Filtered by customer for Assign Inspection dropdown |
| 34 | Admin — Sites | List Sites | `/admin/sites` | GET | ✅ Done | Paginated |
| 35 | Admin — Sites | Search Sites | `/admin/sites/search` | GET | ✅ Done | `?q=` query param |
| 36 | Admin — Sites | Get Site Details | `/admin/sites/{id}` | GET | ✅ Done | |
| 37 | Admin — Sites | Add Site | `/admin/sites` | POST | ✅ Done | |
| 38 | Admin — Sites | Update Site | `/admin/sites/{id}` | PATCH | ✅ Done | |
| 39 | Admin — Sites | Delete Site | `/admin/sites/{id}` | DELETE | ✅ Done | |
| 40 | Admin — Dashboard | Dashboard Counts & Recent Feed | `/admin/dashboard/counts` | GET | ✅ Done | Dynamic counts (customers, sites, equipment, officers, inspections, certificates) & live activity feed |
| 41 | Customer — Dashboard | Customer Dashboard Counts | `/admin/dashboard/counts` | GET | ✅ Done | Dynamic counts (sites, equipment, operational, maintenance, alerts, unread notifs) |
| 42 | Customer — Sites | My Sites List | `/my-sites?per_page=15&page=1` | GET | ✅ Done | Paginated customer sites list with pull-to-refresh & infinite scroll |
| 43 | Customer — Sites | My Site Details By ID | `/my-sites/{id}` | GET | ✅ Done | Site details, plant name, equipment units & operational status |
| 44 | Officer — Dashboard | Officer Dashboard Counts | `/admin/dashboard/counts` | GET | ✅ Done | Dynamic counts (todays_visits, pending, completed_this_month, upcoming_next_7_days, next_visit, recent_reports) |

---

## 🆕 Newly Added Endpoints in Postman Collection (Ready for Integration)

| # | Module | Functionality | API Endpoint | Method | Status | Details / Notes |
|---|--------|--------------|-------------|--------|--------|-----------------|
| 44 | Inspector — Dashboard | Shared Dashboard Counts | `/admin/dashboard/counts` | GET | ⏳ Ready | Shared counts API for Inspector portal |
| 45 | Inspector — Sites | Get Assigned / Accessible Sites | `/assigned-sites?status=pending&per_page=15&page=1` | GET | ⏳ Ready | Paginated assigned sites list for inspector |
| 46 | Inspector — Sites | Get Assigned Shift / Site By ID | `/assigned-sites/{id}` | GET | ⏳ Ready | Single assigned site details |
| 47 | Inspector — History | Completed Inspection History | `/history?per_page=15&page=1` | GET | ⏳ Ready | Completed inspection history for inspector |

---

## 📋 Pending APIs (Not yet available on live server)

| # | Module | Functionality | API Endpoint | Status | Comment |
|---|--------|--------------|-------------|--------|---------|
| — | Admin — Equipment | List / Add / Edit / Delete Equipment | `/admin/equipment` | ❌ Pending Backend | Localhost only in Postman |
| — | Admin — Checkpoints | Checkpoints Master CRUD | `/admin/checkpoints` | ❌ Pending Backend | Localhost only in Postman |
| — | Admin — Inspections | Assign Inspection Submit | TBD | ❌ Pending Backend | Form UI ready, live POST endpoint pending |
| — | Officer — Checklist | Submit Dynamic Audit Checklist | TBD | ❌ Pending Backend | Checklists JSON ready, live submission endpoint pending |
