# AI Agent API Integration Rules — Astha Engineering

Mandatory engineering guide for any AI agent integrating REST APIs into the **AsthaEngineering** Flutter codebase. Follow every rule below strictly before writing or modifying code.

---

## 1. Source of Truth for Endpoints & HTTP Methods

Always verify the **exact HTTP method, URL path, headers, query parameters, and request body keys** before coding:

1. **Postman Collection (Primary Reference):**
   - File: `documents/api/asta_engineering_postman_collection.json` (`Asta-Engineering-New`)
   - Never guess field names (`snake_case` vs `camelCase`), HTTP verbs (`POST`, `GET`, `PATCH`, `DELETE`), or multipart `_method: PATCH` overrides—check the exact request item in this file first.
   - **Auth Endpoints Note (Updated Collection):**
     - **Unified Login:** `POST /auth/login` accepts `email`, `password`, and `account_type` (`"admin"`, `"officer"`, or `"customer"`).
     - **Admin Signup:** `POST /admin/auth/signup` requires `name`, `enterprise_name`, `employee_license_code`, `email`, `phone`, `password`, `password_confirmation`, and `terms_accepted: true`.
   - **Newly Added Modules in Postman Collection:**
     - **Inspector Sites:** `GET /assigned-sites?status=pending&per_page=15&page=1` & `GET /assigned-sites/{id}`.
     - **Inspector History:** `GET /history?per_page=15&page=1` (completed inspection history).
     - **Customer Sites:** `GET /my-sites?per_page=15&page=1` & `GET /my-sites/{id}` (customer assigned sites list and details).
     - **Shared Dashboard:** `GET /admin/dashboard/counts` (used by Admin and Inspector portals).
2. **Endpoint Constants:**
   - File: `lib/core/constants/api_endpoints.dart`
   - Base URL: `ApiEndpoints.baseUrl` (`https://terrific-lemonchiffon-dragonfly-40.hostingersite.com/api`)
   - **Rule:** Never hardcode URLs inside datasources, repositories, BLoCs, or screens. Always add a `static const String` constant (or helper method for `:id` paths) inside `ApiEndpoints`.
   - **Rule:** Notice `ApiEndpoints.baseUrl` already ends with `/api`, so endpoint constants MUST start with `/` relative to `/api` (for example: `'/auth/login'`, `'/admin/auth/signup'`, `'/admin/customers'`, `'/admin/customers/$id'`).

---

## 2. Core Network Stack (Mandatory Usage)

Do NOT instantiate raw `Dio()` or `http` clients inside features. Always inject and use the shared network layer:

- **`ApiClient`** (`lib/core/network/api_client.dart`, registered in `sl<ApiClient>()` via `lib/core/di/injection_container.dart`):
  - `get(path, queryParameters: ..., onCacheData: ..., showToaster: ...)`
  - `post(path, data: ..., options: ..., showToaster: ...)`
  - `put(...)` / `patch(...)` / `delete(...)`
  - `postMultipartData(path, body, multipartBody, ...)` — use `MultipartBody(key: '...', file: ...)` from `lib/core/network/multipart.dart` for file/image uploads (and pass `'_method': 'PATCH'` in `body` when the Postman collection uses `POST` with `_method=PATCH` for multipart updates like Staff profile image).
- **Public / Unauthenticated Endpoints (`no_auth`):**
  - For `signup`, `login`, `forgot-password`, `verify-otp`, `resend-otp`, `reset-password`, `email-login`, pass:
    ```dart
    options: Options(headers: {'no_auth': true})
    ```
  - For authenticated routes, do NOT manually attach `Authorization` headers—`ApiClient` automatically reads the token via `TokenManager.getToken()`.
- **Token Security (`TokenManager`):**
  - File: `lib/core/services/token_manager.dart` (`FlutterSecureStorage`)
  - Save token using `await TokenManager.saveToken(token)` on login/signup/verify-otp; clear using `await TokenManager.clearToken()` on logout.
  - **Forbidden:** Never store auth tokens or passwords in `SharedPreferences`.
- **Response Parsing & Error Handling:**
  - `ApiClient` returns `ResponseModel` (`lib/core/network/response_model.dart`) with `isSuccess`, `message`, `body`, `statusCode`, `errors`, and `token`.
  - Wrap remote calls cleanly; if `!response.isSuccess`, extract the first field validation error (`response.errors?.first.message`) or `response.message` and throw a clean `ServerException` / return `Failure` so the UI never displays raw stack traces.
  - Do NOT silently fall back to dummy/mock hardcoded arrays on API error unless an explicit offline cache (`LocalStorageService`) strategy is intended.

---

## 3. Clean Architecture Layer Flow

Every feature MUST strictly follow:

```text
Screen (UI / BlocBuilder / BlocConsumer)
  ↓ triggers Event
BLoC (`presentation/bloc/`)
  ↓ calls
UseCase (`domain/usecases/`)
  ↓ calls abstract interface
Repository Interface (`domain/repositories/`)
  ↓ implemented by
RepositoryImpl (`data/repositories/`)
  ↓ calls
RemoteDataSource (`data/datasources/`) → uses `ApiClient` + `ApiEndpoints` → parses `Model` (`fromJson` / `toJson`)
```

- **Never** call `ApiClient` directly from a Screen, Widget, or BLoC.
- Register new datasources, repositories, usecases, and BLoCs inside `lib/core/di/injection_container.dart`.

---

## 4. Loading, Skeleton Loading, Pull-to-Refresh, Empty & Error UX Rules

Choose the exact loading and refresh pattern matching each screen type:

| Screen / Action Type | Initial Load | Action / Submit | Refresh Mechanism | Error / Empty Handling |
| :--- | :--- | :--- | :--- | :--- |
| **List Screens** (Customers, Sites, Equipment, Staff, Notifications, Checkpoints, Reports) | **`SkeletonListLoader`** (`lib/core/widgets/skeleton_loader.dart`) | Dialog/Delete inline progress or snackbar | **`RefreshIndicator`** wrapping the `ListView` (`physics: AlwaysScrollableScrollPhysics()`) | `ErrorViewWidget` (with `onRetry`) + `EmptyStateWidget` |
| **Dashboard Screens** (Admin, Officer, Customer) | **`SkeletonDashboardLoader`** | Card/Action loading state | **`RefreshIndicator`** wrapping `SingleChildScrollView` (`physics: AlwaysScrollableScrollPhysics()`) | `ErrorViewWidget` (with `onRetry`) |
| **Detail / Profile Screens** (Customer Details, Site Details, Officer Details, Profile) | **`SkeletonDetailLoader`** | Edit button / Delete action loading | **`RefreshIndicator`** wrapping `SingleChildScrollView` (`physics: AlwaysScrollableScrollPhysics()`) | `ErrorViewWidget` (with `onRetry`) |
| **Form / Auth Submit Screens** (Login, Signup, OTP, Add/Edit Customer, Site, Staff, Equipment, Profile, Change Password) | N/A (or `SkeletonDetailLoader` if fetching dropdown masters first) | **`CustomButton(isLoading: state is ...Loading)`** (`lib/core/widgets/custom_button.dart`) | N/A | SnackBar via `ScaffoldMessenger` / `ApiChecker` + field validation |
| **Pagination / Load More & Template Switching** | `SkeletonListLoader` for page 1 | Footer **`CustomLoader`** (`lib/core/widgets/custom_loader.dart`) | Pull-to-refresh resets `page = 1` | Keep existing page 1 items and show SnackBar on load-more error |

### Detailed UX Implementation Rules

1. **Skeleton Loading (Mandatory on Data Fetch Screens):**
   - Never show a plain centered `CircularProgressIndicator` (`CustomLoader`) as the main loading UI on List, Dashboard, or Detail screens.
   - Always use `SkeletonListLoader()`, `SkeletonDashboardLoader()`, or `SkeletonDetailLoader()` from `lib/core/widgets/skeleton_loader.dart` (or compose custom layouts with `SkeletonBox`) while the initial fetch state is loading.
   - During **Pull-to-Refresh**, do NOT replace existing visible list items with a skeleton—let `RefreshIndicator` show the top pull spinner while updating the data in place.
2. **Pull-to-Refresh (`RefreshIndicator`) Rules:**
   - Every List, Notification, Report, and Dashboard screen MUST support pull-to-refresh via `RefreshIndicator(onRefresh: ...)`.
   - Always use `physics: const AlwaysScrollableScrollPhysics()` on the scrollable widget—including when showing `EmptyStateWidget` or `ErrorViewWidget` inside a `SingleChildScrollView`/`LayoutBuilder`—so the user can always pull down to retry/refresh even on empty screens.
3. **Button Loading (`CustomButton.isLoading`) Rules:**
   - Every submit/save/login/signup/verify/delete action MUST set `isLoading: true` on `CustomButton` while the API request is in flight (`onPressed` is automatically disabled inside `CustomButton` when `isLoading` is `true`, preventing duplicate submissions).
4. **Search & Pagination Rules:**
   - For endpoints with `?q=...&per_page=15&page=1` (Customers, Sites, Staff, Checkpoints):
     - Debounce search input (`400ms` `Timer`) before firing the search event to avoid spamming the backend on every keystroke.
     - Cancel pending debounce timer in `dispose()`.
     - Track `currentPage`, `hasMore`, and `isLoadingMore` in BLoC state; fetch next page when scroll controller nears bottom (`maxScrollExtent - 200`).
5. **Error & Empty State Rules:**
   - When initial load fails → render `ErrorViewWidget(message: state.message, onRetry: ...)` (`lib/core/widgets/error_view_widget.dart`).
   - When initial load succeeds with an empty list `[]` → render `EmptyStateWidget(...)` (`lib/core/widgets/empty_state_widget.dart`) with a relevant icon and CTA button (e.g., "Clear Search" or "Add Customer").
   - When a mutation (`POST`, `PATCH`, `DELETE`) fails → show a friendly error `SnackBar` (`AppColors.error`) without clearing the user's entered form text.

---

## 5. Mandatory Verification Checklist Before Completing Any API Task

After integrating each API:
1. Check field mapping against `documents/api/asta_engineering_postman_collection.json` (100% key parity).
2. Confirm `no_auth: true` is set only for public auth endpoints, and `TokenManager` saves/clears JWT securely.
3. Confirm Skeleton loader (initial), `RefreshIndicator` (lists/dashboards/details), `CustomButton(isLoading: ...)` (forms), `ErrorViewWidget`, and `EmptyStateWidget` are all wired properly.
4. Write/update unit tests for Model `fromJson`/`toJson`, Repository, and UseCase.
5. Run `flutter analyze && flutter test` and verify zero warnings/errors and 100% passing tests.
