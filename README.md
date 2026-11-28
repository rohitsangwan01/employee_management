# Employee Management Application

A full-stack Employee Management application built with **Laravel (PHP)** for the REST API backend and **Flutter (Material 3 + Riverpod MVVM)** for the frontend, using **SQLite** by default with optional support for any SQL-based database (MySQL, PostgreSQL, SQL Server).

---

## Screenshots

| Web | Desktop App (macOS) |
| :---: | :---: |
| ![Web Screenshot](assets/web.png) | ![Desktop App Screenshot](assets/mac.png) |

---

## Project Structure

```text
project/
├── assets/                   # Screenshots for README
│   ├── mac.png
│   └── web.png
├── backend/                  # Laravel REST API + SQLite (default)
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/Api/EmployeeController.php
│   │   │   ├── Requests/StoreEmployeeRequest.php
│   │   │   ├── Requests/UpdateEmployeeRequest.php
│   │   │   └── Resources/EmployeeResource.php
│   │   └── Models/Employee.php
│   ├── database/
│   │   ├── migrations/2026_11_28_000001_create_employees_table.php
│   │   ├── seeders/EmployeeSeeder.php
│   │   └── database.sqlite
│   ├── routes/api.php
│   └── tests/Feature/EmployeeApiTest.php
├── frontend/                 # Flutter app (MVVM with Riverpod + Dio)
│   ├── lib/
│   │   ├── core/
│   │   │   ├── config/api_config.dart
│   │   │   └── network/dio_client.dart
│   │   ├── models/employee.dart
│   │   ├── repositories/employee_repository.dart
│   │   ├── viewmodels/employee_list_viewmodel.dart
│   │   ├── views/
│   │   │   ├── employee_list_page.dart
│   │   │   └── widgets/
│   │   │       ├── employee_card.dart
│   │   │       ├── employee_form_sheet.dart
│   │   │       └── summary_header.dart
│   │   └── main.dart
│   └── test/employee_management_test.dart
└── README.md
```

---

## 1. Backend Setup (`backend/`)

### Prerequisites
- PHP 8.2+
- Composer

### Run with SQLite (Default)

```bash
cd backend
composer install
cp .env.example .env          # Skip if .env already exists
php artisan key:generate
touch database/database.sqlite
php artisan migrate --seed
php artisan serve
```

The API will be available at `http://127.0.0.1:8000/api`.

### Optional: Attach Any SQL Database (MySQL / PostgreSQL / SQL Server)

Because Laravel uses Eloquent + PDO, you can switch from SQLite to MySQL, PostgreSQL, or SQL Server without changing any application code. Update `backend/.env`:

**MySQL:**
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=employee_management
DB_USERNAME=root
DB_PASSWORD=your_password
```

**PostgreSQL:**
```env
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=employee_management
DB_USERNAME=postgres
DB_PASSWORD=your_password
```

Then run:
```bash
php artisan migrate --seed
```

### API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Health check |
| `GET` | `/api/employees` | List employees (supports `?search=` and `?status=active\|inactive\|highlighted`) |
| `POST` | `/api/employees` | Create an employee |
| `GET` | `/api/employees/{id}` | Get a single employee |
| `PATCH` | `/api/employees/{id}` | Update employee fields / toggle `is_active` |
| `DELETE` | `/api/employees/{id}` | Delete an employee |

### Backend Tests

```bash
cd backend
php artisan test
```

---

## 2. Frontend Setup (`frontend/`)

### Prerequisites
- Flutter SDK (3.x+)

### Architecture (MVVM)
- **Model (`lib/models/employee.dart`):** Immutable `Employee`, `EmployeeSummary`, and `EmployeePayload` classes with JSON serialization and local tenure helpers.
- **Repository (`lib/repositories/employee_repository.dart`):** `EmployeeRepository` abstraction implemented by `DioEmployeeRepository`, isolating HTTP calls from ViewModels.
- **ViewModel (`lib/viewmodels/employee_list_viewmodel.dart`):** `EmployeeListViewModel` (`AsyncNotifier<EmployeeListState>`) managing loading/error states, search, filter chips, and CRUD mutations.
- **View (`lib/views/`):** Material 3 UI (`EmployeeListPage`, `SummaryHeader`, `EmployeeCard`, `EmployeeFormSheet`) consuming Riverpod state reactively.

### Run the App

Make sure the Laravel backend is running (`php artisan serve`), then:

```bash
cd frontend
flutter pub get
flutter run
```

**API Base URL Defaults:**
- **Android Emulator:** `http://10.0.2.2:8000/api`
- **iOS Simulator / macOS / Web / Desktop:** `http://127.0.0.1:8000/api`

To point to a custom host (e.g., a physical device on your local network):
```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:8000/api
```

### Frontend Analysis & Tests

```bash
cd frontend
flutter analyze
flutter test
```


