# نظام إدارة المهام والتقارير — ينابيع الخير (Yanabi Al-Khair)

نظام متكامل لإدارة ومتابعة المهام اليومية وإصدار التقارير الدورية للموظفين ومديري الأقسام، مبني بواجهة **Flutter** وباك إند **Laravel REST API** مع مصادقة **Laravel Sanctum** وعقد واجهة برمجية موحد (`API_CONTRACT.md`).

---

## نظرة عامة على النظام

* **واجهة المستخدم (Flutter):** تدعم الاتجاه من اليمين إلى اليسار (RTL)، والتواريخ الميلادية (`YYYY-MM-DD`)، وإدارة المهام، وعرض التقارير (أسبوعي، شهري، سنوي، ومخصص) مع توليد وتصدير تقارير **PDF** عربية محلياً.
* **الباك إند (Laravel REST API):** يوفر مسارات منظمة تحت `/api/v1` للمصادقة عبر Sanctum، وإدارة الأقسام والمستخدمين، وإدارة المهام، وحساب ملخصات التقارير والإحصائيات.
* **الأدوار والصلاحيات:**
  * **موظف (`employee`):** إدارة مهامه الخاصة وعرض تقريره الشخصي.
  * **مدير قسم (`manager`):** إدارة مهامه الخاصة، والاطلاع على موظفي قسمه (`department_id`)، واستعراض تقارير ومهام موظفي القسم حسب الفترة الزمنية.

---

## البنية التقنية

* **الفرونت إند:** Flutter / Dart (تنظيم يعتمد على النماذج `Models`، الخدمات `Services`، والشاشات `Screens`، وطبقة شبكة موحدة مع حفظ التوكن).
* **الباك إند:** PHP & Laravel مع Laravel Sanctum (`Bearer Token`) و`Auth::user()` / `Auth::id()` لتحديد هوية المستخدم الموثق.
* **قاعدة البيانات:** جداول `departments`، `users`، و`tasks` مع `Migrations`، `Factories`، و`Seeders`.

---

## هيكل قاعدة البيانات (ملخص)

* **`departments`:** `id`، `name` (فريد)، `timestamps`.
* **`users`:** `id`، `department_id`، `name`، `user_name` (فريد لتسجيل الدخول)، `password`، `job_title`، `role` (`employee` | `manager`)، `timestamps`.
* **`tasks`:** `id`، `user_id`، `title`، `description`، `start_date` (تاريخ ميلادي `YYYY-MM-DD`)، `status` (`not_started` | `in_progress` | `completed`)، `priority` (`low` | `medium` | `high`)، `timestamps`.

---

## تشغيل المشروع محلياً

### 1. تشغيل باك إند Laravel

```bash
composer install
cp .env.example .env
php artisan key:generate
