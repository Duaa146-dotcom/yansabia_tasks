import 'dart:async';
import '../models/task_model.dart';
import '../models/task_status.dart';
import '../models/task_priority.dart';

/// Abstract Task Service Interface
///
/// Designed to easily swap between this mock implementation and a real
/// Laravel REST API client using [ApiClient].
abstract class TaskService {
  Future<List<TaskModel>> getTasks({
    int? userId,
    DateTime? startDate,
    TaskStatus? status,
  });

  Future<TaskModel> getTaskById(int taskId);
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<TaskModel> updateTaskStatus(int taskId, TaskStatus status);
  Future<bool> deleteTask(int taskId);
}

/// In-Memory Mock Implementation strictly matching MySQL `tasks` table schema
/// with rich mock data for `user_id = 2` (م. أحمد الكعبي) spanning multiple
/// weeks, months, years, and custom date ranges.
class MockTaskService implements TaskService {
  static final MockTaskService _instance = MockTaskService._internal();
  factory MockTaskService() => _instance;
  MockTaskService._internal();

  static final DateTime _now = DateTime.now();

  final List<TaskModel> _tasks = [
    // ==========================================
    // 1. TODAY'S TASKS (Current Day) - Matching Figma Screenshot Pixel-for-Pixel
    // ==========================================
    TaskModel(
      id: 101,
      userId: 2,
      title: 'تحديث بوابة التبرع الإلكتروني وتكامل بوابات الدفع',
      description:
          'ترقية واجهة الدفع لدعم Apple Pay و مدى وحل مشكلة تأكيد الإيصالات الفورية للمتبرعين.',
      startDate: DateTime(_now.year, _now.month, _now.day, 8, 30),
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 102,
      userId: 2,
      title: 'إعداد تقرير التوزيع الميداني - حملة سُقيا الماء',
      description:
          'مراجعة تقارير المشرفين الميدانيين وإدخال بيانات المستفيدين في نظام الجمعية المركزي.',
      startDate: DateTime(_now.year, _now.month, _now.day, 10, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 103,
      userId: 2,
      title: 'إصلاح عطل خادم الربط الشبكي لقسم الرعاية',
      description:
          'حل مشكلة انقطاع اتصال أجهزة قسم المساعدات العينية مع خادم قاعدة البيانات الرئيسي.',
      startDate: DateTime(_now.year, _now.month, _now.day, 11, 30),
      status: TaskStatus.notStarted,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 104,
      userId: 2,
      title: 'تدريب منسوبي المؤسسة على نظام المهام الجديد',
      description:
          'إجراء ورشة عمل مصغرة لشرح استخدام التطبيق الجديد لرفع وتتبع المهام اليومية والتقارير.',
      startDate: DateTime(_now.year, _now.month, _now.day, 13, 0),
      status: TaskStatus.inProgress,
      priority: TaskPriority.medium,
    ),

    // ==========================================
    // 2. CURRENT WEEK TASKS (Yesterday & Other Days of Active Week)
    // ==========================================
    TaskModel(
      id: 105,
      userId: 2,
      title: 'إعداد النسخ الاحتياطي لقواعد بيانات المستفيدين',
      description:
          'تنفيذ الفحص الدوري والتأكد من حفظ النسخ الاحتياطية المشفرة للسجلات الأسبوعية.',
      startDate: _now.subtract(const Duration(days: 1, hours: 2)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 106,
      userId: 2,
      title: 'تجديد شهادات النطاق والـ SSL لخوادم المؤسسة',
      description:
          'متابعة انتهاء اشتراكات النطاقات الرسمية لجمعية ينابيع الخير وتجديد التشفير.',
      startDate: _now.subtract(const Duration(days: 1, hours: 4)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 107,
      userId: 2,
      title: 'مراجعة تقرير أمن المعلومات للربع السنوي',
      description:
          'التدقيق النهائي على توصيات أمن المعلومات ورفع النتائج لمدير إدارة التقنية.',
      startDate: _now.subtract(const Duration(days: 2)),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 108,
      userId: 2,
      title: 'تحديث بوابة المتطوعين وربطها بالمنصة الوطنية',
      description:
          'مطابقة حقول البيانات والتحقق من رقم الهوية تلقائياً عبر واجهة النفاذ الوطني.',
      startDate: _now.subtract(const Duration(days: 2, hours: 3)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 109,
      userId: 2,
      title: 'فحص تكامل بوابات الرسائل النصية القصيرة SMS',
      description:
          'التأكد من إرسال رسائل الشكر وتأكيد الاستلام لكافة المتبرعين في الحملات.',
      startDate: _now.subtract(const Duration(days: 3)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 110,
      userId: 2,
      title: 'إعادة تهيئة خادم البريد الإلكتروني الداخلي',
      description:
          'تنظيف مساحات التخزين المؤقت وتحديث تصفية البريد العشوائي لحسابات الإدارة.',
      startDate: _now.subtract(const Duration(days: 3, hours: 2)),
      status: TaskStatus.inProgress,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 111,
      userId: 2,
      title: 'أرشفة السجلات المالية الإلكترونية للشهر الماضي',
      description:
          'تصنيف وتقسيم قواعد بيانات التبرعات السابقة وربطها بالأرشيف السحابي المعتمد.',
      startDate: _now.subtract(const Duration(days: 4)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 112,
      userId: 2,
      title: 'تثبيت نظام مكافحة الفيروسات المركزي للأجهزة المكتبية',
      description:
          'نشر حزمة الحماية المحدثة وفحص أجهزة الإدارة المالية وقسم الكفالات.',
      startDate: _now.subtract(const Duration(days: 4, hours: 4)),
      status: TaskStatus.notStarted,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 113,
      userId: 2,
      title: 'إصلاح استعلامات تصدير كشوفات المستفيدين',
      description:
          'تحسين كفاءة استعلامات SQL لتسريع استخراج تقارير التوزيع الإغاثي.',
      startDate: _now.subtract(const Duration(days: 5)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 114,
      userId: 2,
      title: 'تجهيز بيئة الاختبار لتطبيق الجوال',
      description:
          'نشر النسخة التجريبية على بيئة الاختبار وفحص تدفق تسجيل الدخول.',
      startDate: _now.subtract(const Duration(days: 5, hours: 5)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 115,
      userId: 2,
      title: 'توثيق واجهات برمجة التطبيقات API الخاصة بمنصة التبرع',
      description:
          'إعداد ملف Swagger وتوضيح نقاط النهاية الخاصة بالمدفوعات والمشاريع.',
      startDate: _now.subtract(const Duration(days: 6)),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 116,
      userId: 2,
      title: 'مراجعة طلبات الدعم الفني المغلقة واعتماد الإغلاق',
      description:
          'التأكد من رضاء المستخدمين الداخليين وجودة حل المشاكل التقنية المسجلة.',
      startDate: _now.subtract(const Duration(days: 6, hours: 3)),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),

    // ==========================================
    // 3. PREVIOUS WEEK TASKS (7-14 Days Ago)
    // ==========================================
    TaskModel(
      id: 121,
      userId: 2,
      title: 'ترقية خادم قاعدة بيانات MySQL إلى الإصدار 8.0',
      description:
          'أخذ لقطة كاملة للنظام وترقية المحرك وتحسين فهارس جداول التبرعات.',
      startDate: _now.subtract(const Duration(days: 8, hours: 2)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 122,
      userId: 2,
      title: 'ربط نظام تتبع الحوالات البنكية المباشرة',
      description:
          'مطابقة ملفات كشوفات الراجحي والأهلي تلقائياً مع قيود سندات القبض.',
      startDate: _now.subtract(const Duration(days: 9, hours: 4)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 123,
      userId: 2,
      title: 'تهيئة جدار الحماية للشبكة الفرعية لقسم المحاسبة',
      description:
          'عزل حركة مرور شبكة المحاسبة وتعيين صلاحيات الوصول على مستوى الـ IP.',
      startDate: _now.subtract(const Duration(days: 10, hours: 1)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 124,
      userId: 2,
      title: 'فحص سرعة تحميل صفحات موقع المؤسسة الرئيسي',
      description:
          'ضغط الصور وتفعيل التخزين المؤقت CDN على خوادم Cloudflare.',
      startDate: _now.subtract(const Duration(days: 11, hours: 3)),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 125,
      userId: 2,
      title: 'تطوير لوحة متابعة كفالات الأيتام الشهرية',
      description:
          'برمجة رسوم بيانية توضح نسبة السداد وتنبيه المشرفين بالحالات المتأخرة.',
      startDate: _now.subtract(const Duration(days: 12, hours: 5)),
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 126,
      userId: 2,
      title: 'فحص التوافقية مع متصفحات الأجهزة الذكية الحديثة',
      description:
          'اختبار واجهة المتبرع على Safari و Chrome لنظامي iOS و Android.',
      startDate: _now.subtract(const Duration(days: 13, hours: 2)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),

    // ==========================================
    // 4. NEXT WEEK TASKS (Scheduled for the Coming Week)
    // ==========================================
    TaskModel(
      id: 131,
      userId: 2,
      title: 'إطلاق حملة التبرع الرمضانية الاستباقية تقنياً',
      description:
          'فحص جهوزية بوابات الدفع لتحمل ذروة الزيارات المتوقعة في الحملة.',
      startDate: _now.add(const Duration(days: 2, hours: 2)),
      status: TaskStatus.notStarted,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 132,
      userId: 2,
      title: 'تجديد عقود الصيانة السنوية لأجهزة البصمة والتحضير',
      description:
          'التواصل مع الوكيل المعتمد لجدولة الزيارة الميدانية وتحديث برامج البصمة.',
      startDate: _now.add(const Duration(days: 4, hours: 3)),
      status: TaskStatus.notStarted,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 133,
      userId: 2,
      title: 'فحص وتدقيق سجلات أمان كلمات المرور للموظفين',
      description:
          'فرض سياسة كلمات المرور المعقدة وتفعيل التحقق الثنائي 2FA لجميع الحسابات.',
      startDate: _now.add(const Duration(days: 6, hours: 1)),
      status: TaskStatus.notStarted,
      priority: TaskPriority.high,
    ),

    // ==========================================
    // 5. PAST MONTHS IN CURRENT YEAR (Monthly & Yearly Reporting)
    // ==========================================
    TaskModel(
      id: 141,
      userId: 2,
      title: 'أتمتة إصدار بطاقات المستفيدين الرقمية',
      description:
          'توليد بطاقات QR ذكية للأسر المستفيدة لصرف السلال الغذائية من منافذ التوزيع.',
      startDate: DateTime(_now.year, (_now.month > 1 ? _now.month - 1 : 12), 15, 9, 30),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 142,
      userId: 2,
      title: 'تكامل بوابة الرسائل التفاعلية عبر تطبيق WhatsApp Business',
      description:
          'تفعيل روبوت الرد الآلي للرد على استفسارات المتبرعين والمستفيدين 24/7.',
      startDate: DateTime(_now.year, (_now.month > 1 ? _now.month - 1 : 12), 22, 11, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 143,
      userId: 2,
      title: 'تحليل ثغرات الأمان واختبار الاختراق الداخلي',
      description:
          'إجراء فحص أمني شامل للشبكة المحلية والمواقع المنشورة وفق معايير الهيئة الوطنية للأمن السيبراني.',
      startDate: DateTime(_now.year, (_now.month > 2 ? _now.month - 2 : 11), 10, 10, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 144,
      userId: 2,
      title: 'إنشاء لوحة مؤشرات الأداء الرقمية لمجلس الإدارة',
      description:
          'عرض إحصائيات التبرعات وأعداد الأسر المستفيدة ونسب إنجاز المشاريع الإغاثية لحظياً.',
      startDate: DateTime(_now.year, (_now.month > 2 ? _now.month - 2 : 11), 18, 14, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 145,
      userId: 2,
      title: 'إعادة هيكلة شبكة التخزين الداخلي NAS للمؤسسة',
      description:
          'توزيع مصفوفات التخزين وتحديد صلاحيات المشاركة لكل قسم وفق الهيكل الإداري.',
      startDate: DateTime(_now.year, (_now.month > 3 ? _now.month - 3 : 10), 5, 8, 30),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),

    // Specific January/February 2026 tasks matching custom date range in Figma (Jan-Feb 2026)
    TaskModel(
      id: 151,
      userId: 2,
      title: 'تطوير نظام متابعة سداد إيجارات الأسر المتعففة',
      description:
          'ربط منصة الجمعية مع منصة إيجار للتحقق التلقائي من عقود الإيجار المعتمدة.',
      startDate: DateTime(2026, 1, 20, 8, 30),
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 152,
      userId: 2,
      title: 'إطلاق مسار التبرع السريع بالبطاقات الائتمانية الدولية',
      description:
          'تفعيل الدفع ببطاقات Visa و Mastercard الدولية للمتبرعين من خارج المملكة.',
      startDate: DateTime(2026, 1, 22, 10, 15),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 153,
      userId: 2,
      title: 'مراجعة أداء خوادم التبرع قبل موسم الشتاء الإغاثي',
      description:
          'رفع قدرة المعالجات وزيادة الذاكرة العشوائية للخادم الرئيسي لاستيعاب الزيارات.',
      startDate: DateTime(2026, 1, 25, 9, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 154,
      userId: 2,
      title: 'تحديث سجلات الحضور الذكي ومطابقتها مع المهام',
      description:
          'ربط تطبيق تسجيل الحضور الميداني مع نظام تسجيل المهام المنجزة للمشرفين.',
      startDate: DateTime(2026, 2, 2, 12, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 155,
      userId: 2,
      title: 'إعداد وثائق الحوكمة التقنية ومتطلبات المركز الوطني',
      description:
          'استيفاء معايير الحوكمة والشفافية الإلكترونية وفق تعليمات المركز الوطني للقطاع غير الربحي.',
      startDate: DateTime(2026, 2, 4, 11, 30),
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
    ),

    // ==========================================
    // 6. PREVIOUS YEAR TASKS (2025) - For Yearly Comparative Reports
    // ==========================================
    TaskModel(
      id: 161,
      userId: 2,
      title: 'تأسيس البنية التحتية السحابية لمنصة ينابيع الخير',
      description:
          'نقل الخوادم المحلية إلى البنية السحابية المعتمدة وتجهيز بيئات العمل المعزولة.',
      startDate: DateTime(2025, 11, 15, 10, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 162,
      userId: 2,
      title: 'ربط نظام المحاسبة السحابي مع هيئة الزكاة والضريبة والجمارك',
      description:
          'تطبيق متطلبات الفوترة الإلكترونية (المرحلة الثانية) وإصدار إيصالات التبرع المتوافقة.',
      startDate: DateTime(2025, 12, 1, 9, 30),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 163,
      userId: 2,
      title: 'إعادة تصميم بوابة المستفيدين لتسهيل التقديم الإلكتروني',
      description:
          'تبسيط نماذج تقديم طلبات الدعم وتقليص عدد الخطوات لخدمة كبار السن والأسر.',
      startDate: DateTime(2025, 10, 20, 13, 15),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 164,
      userId: 2,
      title: 'تركيب كاميرات المراقبة الرقمية لغرفة الخوادم الرئيسية',
      description:
          'تفعيل المراقبة الأمنية والتحكم في الدخول البيومتري لمركز البيانات.',
      startDate: DateTime(2025, 8, 14, 11, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),

    // ==========================================
    // 7. MANAGER'S TASKS (userId = 1: م. أحمد الكعبي - مدير القسم)
    // ==========================================
    TaskModel(
      id: 171,
      userId: 1,
      title: 'اعتماد خطة التحول الرقمي السنوية لمؤسسة ينابيع الخير',
      description:
          'مراجعة الأهداف التشغيلية التقنية والموازنة التقديرية مع الإدارة التنفيذية.',
      startDate: DateTime(_now.year, _now.month, _now.day, 9, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 172,
      userId: 1,
      title: 'مراجعة مؤشرات الأداء للربع السنوي مع الإدارة التنفيذية',
      description:
          'عرض نسب إنجاز مشاريع التقنية ونسب حل بلاغات الدعم الفني للمستفيدين.',
      startDate: _now.subtract(const Duration(days: 1)),
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 173,
      userId: 1,
      title: 'تدقيق ميزانية البنية التحتية وتراخيص السحابة المعتمدة',
      description:
          'مطابقة تكاليف استضافة قواعد البيانات وحزم الأمان السحابية للعام المالي.',
      startDate: _now.subtract(const Duration(days: 3)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 174,
      userId: 1,
      title: 'اعتماد تقارير إنجاز المهام الأسبوعية لمنسوبي قسم التقنية',
      description:
          'التدقيق النهائي على المهام المنجزة وتحديث تقييم الإنتاجية الدوري للمهندسين.',
      startDate: _now.subtract(const Duration(days: 5)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 175,
      userId: 1,
      title: 'اجتماع متطلبات الحوكمة الرقمية مع المركز الوطني للقطاع غير الربحي',
      description:
          'استعراض التوافقية مع المعايير التقنية وضوابط الشفافية وحماية البيانات.',
      startDate: _now.subtract(const Duration(days: 10)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 176,
      userId: 1,
      title: 'تطوير خطة استمرارية الأعمال وإدارة الكوارث الرقمية',
      description:
          'إجراء تجربة وهمية لاسترجاع البيانات والأنظمة الحيوية من الموقع التبادلي.',
      startDate: DateTime(_now.year, (_now.month > 1 ? _now.month - 1 : 12), 12),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 177,
      userId: 1,
      title: 'خطة استقطاب وتعيين الكفاءات التقنية لفريق الذكاء الاصطناعي',
      description:
          'تحديد الاحتياج الوظيفي وإعداد اختبارات القبول الفنية لمهندسي البيانات.',
      startDate: DateTime(2025, 12, 10),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),

    // ==========================================
    // 8. SARA AL-OTAIBI'S TASKS (userId = 3: سارة العتيبي - مهندسة برمجيات)
    // ==========================================
    TaskModel(
      id: 181,
      userId: 3,
      title: 'برمجة واجهة تسجيل المتبرعين عبر النفاذ الوطني الموحد',
      description:
          'التحقق المباشر من هوية المتبرع وتعبئة الحقول آلياً لتقليص زمن التسجيل.',
      startDate: DateTime(_now.year, _now.month, _now.day, 10, 30),
      status: TaskStatus.inProgress,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 182,
      userId: 3,
      title: 'تطوير نظام إشعارات كفالة الأيتام التلقائي للمستفيدين',
      description:
          'إرسال إشعارات فورية عبر الرسائل القصيرة وتطبيق الجوال عند إيداع الكفالة.',
      startDate: _now.subtract(const Duration(days: 1)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 183,
      userId: 3,
      title: 'حل مشكلات توافق واجهات تطبيق الجوال مع الأجهزة اللوحية',
      description:
          'إعادة ضبط القياسات المرنة لصفحات المتجر الإغاثي على شاشات iPad و Tablet.',
      startDate: _now.subtract(const Duration(days: 2)),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 184,
      userId: 3,
      title: 'تحديث مكتبات التشفير وشهادات الأمان لمنصة الإدارة',
      description:
          'ترقية حزم الاتصال المشفر وفحص ثغرات الحماية للواجهات البرمجية REST.',
      startDate: _now.subtract(const Duration(days: 4)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 185,
      userId: 3,
      title: 'إضافة دعم المدفوعات الدورية بالاستقطاع البنكي التلقائي',
      description:
          'ربط بوابة الدفع مع خدمات البنك المركزي لتكرار التبرع الشهري باختيار المتبرع.',
      startDate: _now.subtract(const Duration(days: 8)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 186,
      userId: 3,
      title: 'إعداد شاشات تقارير الإنتاجية التفاعلية للمشرفين',
      description:
          'برمجة رسوم بيانية تفاعلية لمعدلات التوزيع والإنجاز اليومي للفرق الميدانية.',
      startDate: DateTime(_now.year, (_now.month > 1 ? _now.month - 1 : 12), 18),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 187,
      userId: 3,
      title: 'تطوير محرك البحث الداخلي لسجلات كفالات الأسر',
      description:
          'تسريع استرجاع ملفات الحالات المسجلة بالأرقام الوطنية والأسماء المركبة.',
      startDate: DateTime(2025, 11, 20),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),

    // ==========================================
    // 9. KHALED AL-DOSARI'S TASKS (userId = 4: خالد الدوسري - أخصائي شبكات ودعم فني)
    // ==========================================
    TaskModel(
      id: 191,
      userId: 4,
      title: 'صيانة وتهيئة خوادم الشبكة المحلية لقسم الرعاية الاجتماعية',
      description:
          'فحص توصيلات الألياف البصرية وإعادة ضبط مفاتيح التحويل Cisco بمبنى الرعاية.',
      startDate: DateTime(_now.year, _now.month, _now.day, 11, 0),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 192,
      userId: 4,
      title: 'فحص أجهزة البصمة والتحضير الذكي لجميع الفروع الميدانية',
      description:
          'مزامنة التوقيت الزمني لسجلات الحضور والانصراف مع الخادم السحابي المركزي.',
      startDate: _now.subtract(const Duration(days: 1)),
      status: TaskStatus.inProgress,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 193,
      userId: 4,
      title: 'استبدال جدار الحماية وتحديث سياسات المرور للإدارة المالية',
      description:
          'عزل أجهزة المحاسبين عن الشبكة المفتوحة وتفعيل التحقق عبر الشهادات الرقمية.',
      startDate: _now.subtract(const Duration(days: 3)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 194,
      userId: 4,
      title: 'إعداد شبكة إنترنت آمنة ومعزولة للمتطوعين وزوار المعرض الخيري',
      description:
          'تحديد سرعة النطاق ومنع الوصول لشبكات الأنظمة الإدارية الداخلية للجمعية.',
      startDate: _now.subtract(const Duration(days: 6)),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 195,
      userId: 4,
      title: 'صيانة وحدات تزويد الطاقة الاحتياطية UPS لغرفة الخوادم',
      description:
          'فحص بطاريات الطوارئ واختبار التشغيل التلقائي عند انقطاع التيار الكهربائي.',
      startDate: _now.subtract(const Duration(days: 11)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 196,
      userId: 4,
      title: 'إعادة تدوير وتهيئة 15 جهاز حاسب مكتبي للملتحقين الجدد',
      description:
          'تثبيت نظام التشغيل المعتمد وتفعيل مضادات الفيروسات وبرامج التشفير المؤسسي.',
      startDate: DateTime(_now.year, (_now.month > 1 ? _now.month - 1 : 12), 8),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 197,
      userId: 4,
      title: 'تمديد كابلات الشبكة لمنطقة المستودعات المركزية لمشروع سُقيا الماء',
      description:
          'ربط كاميرات المراقبة وأجهزة قارئات الباركود بشبكة الإدارة المركزية.',
      startDate: DateTime(2025, 9, 14),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),

    // ==========================================
    // 10. NOURA AL-QAHTANI'S TASKS (userId = 5: نورة القحطاني - محللة نظم قواعد بيانات)
    // ==========================================
    TaskModel(
      id: 201,
      userId: 5,
      title: 'تحسين كفاءة استعلامات قاعدة بيانات المستفيدين وسرعة التقارير',
      description:
          'إعادة بناء الفهارس وضغط الجداول القديمة لتقليص زمن معالجة كشوفات التوزيع.',
      startDate: DateTime(_now.year, _now.month, _now.day, 8, 45),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 202,
      userId: 5,
      title: 'أتمتة تصدير البيانات المالية لهيئة الزكاة والضريبة والجمارك',
      description:
          'مطابقة ملفات الإقرارات الإلكترونية وضمان صحة الأرقام الضريبية لجهات الدعم.',
      startDate: _now.subtract(const Duration(days: 1)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 203,
      userId: 5,
      title: 'إعداد النسخ الاحتياطي التراكمي الشامل لقواعد بيانات الأيتام',
      description:
          'تنفيذ التحقق التلقائي من سلامة النسخة المشفرة وتأكيد رفعها للمخزن السحابي.',
      startDate: _now.subtract(const Duration(days: 2)),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 204,
      userId: 5,
      title: 'تصميم نموذج قاعدة البيانات لتطبيق المساعدات العينية الجديد',
      description:
          'رسم العلاقات Entity-Relationship لجداول المستودعات والأسر المستفيدة.',
      startDate: _now.subtract(const Duration(days: 4)),
      status: TaskStatus.inProgress,
      priority: TaskPriority.medium,
    ),
    TaskModel(
      id: 205,
      userId: 5,
      title: 'تنظيف وتوحيد السجلات المكررة لأرقام الهويات الوطنية للمستفيدين',
      description:
          'دمج الملفات المتعددة للأسرة الواحدة لمنع ازدواجية صرف السلال الغذائية.',
      startDate: _now.subtract(const Duration(days: 9)),
      status: TaskStatus.completed,
      priority: TaskPriority.low,
    ),
    TaskModel(
      id: 206,
      userId: 5,
      title: 'بناء استعلامات التقارير الإحصائية للجمعية العمومية السنوية',
      description:
          'استخراج إجمالي مبالغ التبرعات وأعداد الأسر المستفيدة مصنفة جغرافياً.',
      startDate: DateTime(_now.year, (_now.month > 1 ? _now.month - 1 : 12), 25),
      status: TaskStatus.completed,
      priority: TaskPriority.high,
    ),
    TaskModel(
      id: 207,
      userId: 5,
      title: 'ترحيل قواعد البيانات التاريخية لأرشيف التخزين البارد السحابي',
      description:
          'نقل سجلات التبرعات لما قبل خمس سنوات مع الحفاظ على قابلية الاسترجاع عند الطلب.',
      startDate: DateTime(2025, 10, 5),
      status: TaskStatus.completed,
      priority: TaskPriority.medium,
    ),
  ];

  @override
  Future<List<TaskModel>> getTasks({
    int? userId,
    DateTime? startDate,
    TaskStatus? status,
  }) async {
    await Future.delayed(const Duration(milliseconds: 150));

    var filtered = List<TaskModel>.from(_tasks);

    if (userId != null) {
      filtered = filtered.where((t) => t.userId == userId).toList();
    }

    if (startDate != null) {
      filtered = filtered
          .where(
            (t) =>
                t.startDate.year == startDate.year &&
                t.startDate.month == startDate.month &&
                t.startDate.day == startDate.day,
          )
          .toList();
    }

    if (status != null && status != TaskStatus.all) {
      filtered = filtered.where((t) => t.status == status).toList();
    }

    // Sort: newest start date first, then high priority
    filtered.sort((a, b) {
      final dateComparison = b.startDate.compareTo(a.startDate);
      if (dateComparison != 0) return dateComparison;
      return a.priority.index.compareTo(b.priority.index);
    });

    return filtered;
  }

  @override
  Future<TaskModel> getTaskById(int taskId) async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => throw Exception('المهمة غير موجودة'),
    );
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final newId =
        (_tasks.map((e) => e.id).fold(100, (max, e) => e > max ? e : max)) + 1;
    final created = task.copyWith(id: newId);
    _tasks.insert(0, created);
    return created;
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) throw Exception('المهمة غير موجودة');
    _tasks[index] = task;
    return task;
  }

  @override
  Future<TaskModel> updateTaskStatus(int taskId, TaskStatus status) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) throw Exception('المهمة غير موجودة');

    final current = _tasks[index];
    final updated = current.copyWith(status: status);
    _tasks[index] = updated;
    return updated;
  }

  @override
  Future<bool> deleteTask(int taskId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _tasks.removeWhere((t) => t.id == taskId);
    return true;
  }
}
