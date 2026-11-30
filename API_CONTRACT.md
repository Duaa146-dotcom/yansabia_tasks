# Yanabia Tasks & Reports App — REST API Contract

> **Target Audience:** Laravel Backend Developers / AI Agents implementing Laravel Sanctum REST APIs for the Yanabia Task Reports System.  
> **Target Base URL:** `https://api.yanabia-alkhair.org/api/v1` (or local environment e.g. `http://10.0.2.2:8000/api/v1` for Android emulator / `http://localhost:8000/api/v1`).  
> **Auth Guard:** Laravel Sanctum Bearer Token (`Authorization: Bearer <token>`).  
> **Default Request Headers:**  
> - `Accept: application/json`  
> - `Content-Type: application/json`  
> - `X-Requested-With: XMLHttpRequest`

---

## 1. Entities & Fields (Database Schema & Serialization)

### 1.1 Department (`departments` table)
Represents organizational departments (e.g., قسم تقنية المعلومات, قسم الرعاية الاجتماعية).

| Field Name | Type | Nullable | Description / Flutter Mapping |
| :--- | :--- | :--- | :--- |
| `id` | `integer` (unsigned) | No | Department primary key. `DepartmentModel.id` |
| `name` | `string` | No | Arabic department name. `DepartmentModel.name` |
| `created_at` | `timestamp` | Yes | Standard Laravel timestamp |
| `updated_at` | `timestamp` | Yes | Standard Laravel timestamp |

**JSON Representation:**
```json
{
  "id": 1,
  "name": "قسم تقنية المعلومات"
}
```

---

### 1.2 User / Employee / Manager (`users` table)
Represents application accounts (both staff employees and department managers).

| Field Name | Type | Nullable | Description / Flutter Mapping |
| :--- | :--- | :--- | :--- |
| `id` | `integer` (unsigned) | No | User primary key. `UserModel.id` |
| `department_id` | `integer` (unsigned) | No | Foreign key referencing `departments.id`. `UserModel.departmentId` |
| `name` | `string` | No | Full display name in Arabic (e.g., "م. أحمد الكعبي"). `UserModel.name` |
| `user_name` | `string` (unique) | No | Login username (e.g., `ahmed.k`, `ahmed.manager`). `UserModel.userName` |
| `job_title` | `string` | No | Job position (e.g., "مهندس برمجيات أول", "مدير إدارة تقنية المعلومات"). `UserModel.jobTitle` |
| `role` | `enum('employee', 'manager')` | No | Role key. `UserModel.role` |
| `password` | `string` (hashed) | No | Hidden in API responses |
| `created_at` | `timestamp` | Yes | Standard Laravel timestamp |
| `updated_at` | `timestamp` | Yes | Standard Laravel timestamp |

#### Role Values & Arabic Labels:
* `employee` &rarr; `موظف`
* `manager` &rarr; `مدير قسم`

**JSON Representation:**
```json
{
  "id": 2,
  "department_id": 1,
  "name": "م. أحمد صالح",
  "user_name": "ahmed.k",
  "job_title": "مهندس برمجيات أول",
  "role": "employee"
}
```

---

### 1.3 Task (`tasks` table)
Represents work tasks assigned to users.

| Field Name | Type | Nullable | Description / Flutter Mapping |
| :--- | :--- | :--- | :--- |
| `id` | `integer` (unsigned) | No | Task primary key. `TaskModel.id` |
| `user_id` | `integer` (unsigned) | No | Foreign key referencing `users.id`. `TaskModel.userId` |
| `title` | `string` (255) | No | Title of the task. `TaskModel.title` |
| `description` | `text` | Yes | Detailed description / notes. `TaskModel.description` |
| `start_date` | `datetime` or `date` | No | ISO-8601 string `YYYY-MM-DDTHH:mm:ss` or `YYYY-MM-DD`. `TaskModel.startDate` |
| `status` | `enum('not_started', 'in_progress', 'completed')` | No | Status key. Default: `not_started`. `TaskModel.status` |
| `priority` | `enum('low', 'medium', 'high')` | No | Priority level. Default: `medium` (or `low` in bottom sheet). `TaskModel.priority` |
| `created_at` | `timestamp` | Yes | Standard Laravel timestamp |
| `updated_at` | `timestamp` | Yes | Standard Laravel timestamp |

#### Task Status Enum Values:
| Key | Arabic Label | UI Usage |
| :--- | :--- | :--- |
| `not_started` | `لم تبدأ` | Initial task state |
| `in_progress` | `قيد التنفيذ` | Active task state |
| `completed` | `مكتملة` | Finished task state |
| *(Note on `all`)* | *(الكل)* | *Query filter value only (`status=all` or omit `status`), not stored in DB.* |

#### Task Priority Enum Values:
| Key | Arabic Label | Figma Badge Label | UI Meaning |
| :--- | :--- | :--- | :--- |
| `high` | `عالية` | `أولوية قصوى` | عاجلة جداً |
| `medium` | `متوسطة` | `أولوية متوسطة` | إنجاز خلال يومين |
| `low` | `منخفضة` | `أولوية منخفضة` | عادية • جدول عمل روتيني |

**JSON Representation:**
```json
{
  "id": 101,
  "user_id": 2,
  "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع",
  "description": "ترقية واجهة الدفع لدعم Apple Pay و مدى وحل مشكلة تأكيد الإيصالات الفورية للمتبرعين.",
  "start_date": "2026-01-20T08:30:00.000",
  "status": "in_progress",
  "priority": "high"
}
```

---

## 2. Roles & Permissions Logic

1. **Authentication:**
   - Both `employee` and `manager` log in using the same endpoint `POST /auth/login` supplying `user_name`, `password`, and the expected `role`.
   - The backend validates that the credentials match and that the user's account role matches the requested `role`.

2. **My Tasks Screen (`MyTasksScreen`):**
   - Both `employee` and `manager` have access to the "My Tasks" screen.
   - By default, tasks loaded on this screen must be scoped to the authenticated user (`user_id = auth()->id()`).

3. **Reports Screen (`ReportsScreen`):**
   - **Employee Role:**
     - Can only view their own report and tasks (`user_id = auth()->id()`).
     - The employee selector dropdown is hidden in the UI.
   - **Manager Role:**
     - Can view their own report or any subordinate employee within their department (`department_id = auth()->user()->department_id`).
     - The UI displays the Manager Employee Selector bar (`ManagerEmployeeSelector`) populated from `GET /departments/{department_id}/users`.
     - Selecting a subordinate employee filters reports and task lists for that employee (`user_id = selected_user_id`).

---

## 3. Date Rules & Reports Filtering Logic

### 3.1 Gregorian Calendar Rules
- All dates are **Gregorian** (Miladi / ميلادي).
- Date strings in query parameters and JSON payloads must strictly use ISO-8601 (`YYYY-MM-DD` or `YYYY-MM-DDTHH:mm:ss`).
- Arabic month names used in reporting are Gregorian month transliterations:
  `يناير`, `فبراير`, `مارس`, `أبريل`, `مايو`, `يونيو`, `يوليو`, `أغسطس`, `سبتمبر`, `أكتوبر`, `نوفمبر`, `ديسمبر`.

### 3.2 Report Periods (`date_filter_type`)
1. **`weekly` (أسبوعي):**
   - In the Flutter app, a week runs from **Sunday 00:00:00 to Saturday 23:59:59**.
   - Parameters: `start_date` (Sunday), `end_date` (Saturday).
2. **`monthly` (شهري):**
   - 1st day of the selected month at `00:00:00` to the last day of the month at `23:59:59`.
3. **`yearly` (سنوي):**
   - January 1st `00:00:00` to December 31st `23:59:59`.
4. **`custom` (مخصص):**
   - Any user-defined range from `start_date` to `end_date`.

### 3.3 Summary Metrics Calculation
Aggregated for tasks whose `start_date` falls inclusively between `start_date` and `end_date` for the targeted `user_id`:
- `total_tasks`: Count of all tasks in range.
- `completed_tasks`: Count of tasks where `status = 'completed'`.
- `in_progress_tasks`: Count of tasks where `status = 'in_progress'`.
- `not_started_tasks`: Count of tasks where `status = 'not_started'`.
- `completion_rate`: Formula:  
  $$\text{completion\_rate} = \begin{cases} \left(\frac{\text{completed\_tasks}}{\text{total\_tasks}}\right) \times 100 & \text{if } \text{total\_tasks} > 0 \\ 0.0 & \text{if } \text{total\_tasks} = 0 \end{cases}$$  
  *(Value between `0.0` and `100.0`)*

---

## 4. REST API Endpoints Specification

All endpoints reside under prefix `/api/v1`.

```
/api/v1
  ├── /auth
  │     ├── POST /login
  │     ├── POST /logout
  │     └── GET  /me
  ├── /departments
  │     ├── GET  /
  │     └── GET  /{department_id}/users
  ├── /tasks
  │     ├── GET    /
  │     ├── POST   /
  │     ├── GET    /{id}
  │     ├── PUT    /{id}
  │     ├── PATCH  /{id}/status
  │     └── DELETE /{id}
  └── /reports
        ├── GET /summary
        └── GET /export-pdf
```

---

### 4.1 Authentication Endpoints

#### `POST /auth/login`
Authenticates a user and issues a Sanctum Bearer token.

* **Request Headers:** `Content-Type: application/json`, `Accept: application/json`
* **Request Body:**
```json
{
  "user_name": "ahmed.k",
  "password": "password123",
  "role": "employee",
  "remember_me": true
}
```
* **Validation Rules:**
  - `user_name`: required, string
  - `password`: required, string
  - `role`: required, in:employee,manager
  - `remember_me`: optional, boolean
* **Response 200 OK:**
```json
{
  "success": true,
  "message": "تم تسجيل الدخول بنجاح",
  "data": {
    "token": "1|sanctum_plain_text_token_string_here",
    "user": {
      "id": 2,
      "department_id": 1,
      "name": "م. أحمد صالح",
      "user_name": "ahmed.k",
      "job_title": "مهندس برمجيات أول",
      "role": "employee"
    }
  }
}
```
* **Response 422 Unprocessable Entity:**
```json
{
  "message": "اسم المستخدم أو كلمة المرور غير صحيحة",
  "errors": {
    "user_name": ["اسم المستخدم أو كلمة المرور غير صحيحة"]
  }
}
```

---

#### `POST /auth/logout`
Revokes current access token. Requires Bearer Token.

* **Response 200 OK:**
```json
{
  "success": true,
  "message": "تم تسجيل الخروج بنجاح"
}
```

---

#### `GET /auth/me`
Fetches currently authenticated user profile. Requires Bearer Token.

* **Response 200 OK:**
```json
{
  "success": true,
  "data": {
    "id": 2,
    "department_id": 1,
    "name": "م. أحمد صالح",
    "user_name": "ahmed.k",
    "job_title": "مهندس برمجيات أول",
    "role": "employee"
  }
}
```

---

### 4.2 Department Endpoints

#### `GET /departments`
Lists all foundation departments. Requires Bearer Token.

* **Response 200 OK:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "قسم تقنية المعلومات"
    },
    {
      "id": 2,
      "name": "قسم الرعاية الاجتماعية"
    },
    {
      "id": 3,
      "name": "قسم تنمية الموارد المالية"
    }
  ]
}
```

---

#### `GET /departments/{department_id}/users`
Lists all employees belonging to a specific department. Used by managers to populate the subordinate selector.

* **Authorization:** Authenticated user must belong to `{department_id}` and have `role = 'manager'`.
* **Response 200 OK:**
```json
{
  "success": true,
  "data": [
    {
      "id": 2,
      "department_id": 1,
      "name": "م. أحمد صالح",
      "user_name": "ahmed.k",
      "job_title": "مهندس برمجيات أول",
      "role": "employee"
    },
    {
      "id": 3,
      "department_id": 1,
      "name": "سارة العتيبي",
      "user_name": "sara.otb",
      "job_title": "مهندسة برمجيات",
      "role": "employee"
    },
    {
      "id": 4,
      "department_id": 1,
      "name": "خالد الدوسري",
      "user_name": "khaled.d",
      "job_title": "أخصائي شبكات ودعم فني",
      "role": "employee"
    }
  ]
}
```

---

### 4.3 Task Management Endpoints

#### `GET /tasks`
Fetches a list of tasks with optional query filters.

* **Query Parameters:**
  - `user_id` (optional, integer): Defaults to current user if employee. If caller is manager, can specify any subordinate in their department.
  - `start_date` (optional, string `YYYY-MM-DD`): Filters tasks matching specific day or starting date.
  - `status` (optional, string): One of `in_progress`, `completed`, `not_started`, or `all`.

* **Response 200 OK:**
```json
{
  "success": true,
  "data": [
    {
      "id": 101,
      "user_id": 2,
      "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع",
      "description": "ترقية واجهة الدفع لدعم Apple Pay و مدى وحل مشكلة تأكيد الإيصالات الفورية للمتبرعين.",
      "start_date": "2026-01-20T08:30:00.000",
      "status": "in_progress",
      "priority": "high"
    },
    {
      "id": 102,
      "user_id": 2,
      "title": "إعداد تقرير التوزيع الميداني - حملة سُقيا الماء",
      "description": "مراجعة تقارير المشرفين الميدانيين وإدخال بيانات المستفيدين في نظام الجمعية المركزي.",
      "start_date": "2026-01-20T10:00:00.000",
      "status": "completed",
      "priority": "medium"
    }
  ]
}
```

---

#### `POST /tasks`
Creates a new task.

* **Request Body:**
```json
{
  "user_id": 2,
  "title": "إعداد النسخ الاحتياطي لقواعد بيانات المستفيدين",
  "description": "تنفيذ الفحص الدوري والتأكد من حفظ النسخ الاحتياطية المشفرة للسجلات الأسبوعية.",
  "start_date": "2026-01-20T08:00:00.000",
  "status": "not_started",
  "priority": "high"
}
```
* **Validation Rules:**
  - `user_id`: required, exists:users,id
  - `title`: required, string, max:255
  - `description`: nullable, string
  - `start_date`: required, date
  - `status`: optional, in:not_started,in_progress,completed (default: `not_started`)
  - `priority`: required, in:low,medium,high
* **Response 201 Created:**
```json
{
  "success": true,
  "message": "تمت إضافة المهمة بنجاح",
  "data": {
    "id": 105,
    "user_id": 2,
    "title": "إعداد النسخ الاحتياطي لقواعد بيانات المستفيدين",
    "description": "تنفيذ الفحص الدوري والتأكد من حفظ النسخ الاحتياطية المشفرة للسجلات الأسبوعية.",
    "start_date": "2026-01-20T08:00:00.000",
    "status": "not_started",
    "priority": "high"
  }
}
```

---

#### `GET /tasks/{id}`
Fetches single task details.

* **Response 200 OK:**
```json
{
  "success": true,
  "data": {
    "id": 101,
    "user_id": 2,
    "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع",
    "description": "ترقية واجهة الدفع لدعم Apple Pay و مدى وحل مشكلة تأكيد الإيصالات الفورية للمتبرعين.",
    "start_date": "2026-01-20T08:30:00.000",
    "status": "in_progress",
    "priority": "high"
  }
}
```

---

#### `PUT /tasks/{id}`
Updates full task details (e.g. from `EditTaskBottomSheet`).

* **Request Body:**
```json
{
  "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع - مرحلة 2",
  "description": "إضافة دعم قنوات دفع جديدة وتحديث الإيصالات.",
  "start_date": "2026-01-21T09:00:00.000",
  "status": "in_progress",
  "priority": "high"
}
```
* **Response 200 OK:**
```json
{
  "success": true,
  "message": "تم تحديث المهمة بنجاح",
  "data": {
    "id": 101,
    "user_id": 2,
    "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع - مرحلة 2",
    "description": "إضافة دعم قنوات دفع جديدة وتحديث الإيصالات.",
    "start_date": "2026-01-21T09:00:00.000",
    "status": "in_progress",
    "priority": "high"
  }
}
```

---

#### `PATCH /tasks/{id}/status`
Quick-update task status (from status pill tap in `MyTasksScreen` or task card).

* **Request Body:**
```json
{
  "status": "completed"
}
```
* **Validation Rules:**
  - `status`: required, in:not_started,in_progress,completed
* **Response 200 OK:**
```json
{
  "success": true,
  "message": "تم تحديث حالة المهمة بنجاح",
  "data": {
    "id": 101,
    "user_id": 2,
    "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع",
    "description": "ترقية واجهة الدفع لدعم Apple Pay و مدى وحل مشكلة تأكيد الإيصالات الفورية للمتبرعين.",
    "start_date": "2026-01-20T08:30:00.000",
    "status": "completed",
    "priority": "high"
  }
}
```

---

#### `DELETE /tasks/{id}`
Deletes a task.

* **Response 200 OK:**
```json
{
  "success": true,
  "message": "تم حذف المهمة بنجاح"
}
```

---

### 4.4 Reports Endpoints

#### `GET /reports/summary`
Calculates dynamic completion statistics and returns filtered tasks for a given time window.

* **Query Parameters:**
  - `user_id` (optional, integer): Defaults to current user if employee.
  - `filter_type` (required, string): `weekly`, `monthly`, `yearly`, or `custom`.
  - `start_date` (required, string `YYYY-MM-DD`): Inclusive start date.
  - `end_date` (required, string `YYYY-MM-DD`): Inclusive end date.

* **Response 200 OK:**
```json
{
  "success": true,
  "data": {
    "filter": {
      "date_filter_type": "weekly",
      "start_date": "2026-01-18",
      "end_date": "2026-01-24",
      "user_id": 2,
      "user_name": "م. أحمد صالح"
    },
    "summary": {
      "total_tasks": 10,
      "completed_tasks": 7,
      "in_progress_tasks": 2,
      "not_started_tasks": 1,
      "completion_rate": 70.0
    },
    "tasks": [
      {
        "id": 101,
        "user_id": 2,
        "title": "تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع",
        "description": "ترقية واجهة الدفع لدعم Apple Pay و مدى وحل مشكلة تأكيد الإيصالات الفورية للمتبرعين.",
        "start_date": "2026-01-20T08:30:00.000",
        "status": "completed",
        "priority": "high"
      }
    ],
    "generated_at": "2026-01-20T14:30:00.000000Z"
  }
}
```

---

#### `GET /reports/export-pdf`
Optional backend-generated PDF stream.

* **Query Parameters:** Same as `/reports/summary`.
* **Response 200 OK:** Binary PDF stream (`Content-Type: application/pdf`).  
  *(Note: The Flutter client also has an embedded offline Arabic PDF generator in `ReportService.generatePdfReport`, but this endpoint allows official server-rendered PDF exports).*

---

## 5. Standard Error Response Shape

All 4xx and 5xx responses conform to the standard Laravel JSON error shape:

```json
{
  "message": "بيانات الطلب غير صالحة.",
  "errors": {
    "title": [
      "حقل عنوان المهمة مطلوب."
    ],
    "start_date": [
      "تاريخ البداية ليس تاريخاً صحيحاً."
    ]
  }
}
```

For authorization failures (e.g. employee attempting to access department-wide reports):
* **Status 403 Forbidden:**
```json
{
  "message": "غير مصرح لك بالوصول إلى بيانات هذا المستخدم أو القسم."
}
```
