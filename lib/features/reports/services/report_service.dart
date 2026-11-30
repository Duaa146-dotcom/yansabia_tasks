import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/report_filter.dart';
import '../models/report_model.dart';
import '../utils/report_date_utils.dart';
import '../../tasks/services/task_service.dart';

/// Abstract Report Service Interface
///
/// Easily swappable between [MockReportService] and a backend [LaravelReportService].
abstract class ReportService {
  Future<TaskReportSummary> generateReport(ReportFilter filter);
  Future<Uint8List> generatePdfReport(TaskReportSummary report);
  Future<void> exportAndDownloadReport(
    TaskReportSummary report,
    BuildContext context,
  );
}

/// Real Laravel REST API Implementation calling `GET /api/v1/reports/summary`
/// while maintaining high-fidelity offline/local Arabic RTL PDF generation.
class LaravelReportService implements ReportService {
  final ApiClient _apiClient = ApiClient();
  final MockReportService _pdfDelegate = MockReportService();

  @override
  Future<TaskReportSummary> generateReport(ReportFilter filter) async {
    try {
      final startFormatted =
          '${filter.startDate.year.toString().padLeft(4, '0')}-${filter.startDate.month.toString().padLeft(2, '0')}-${filter.startDate.day.toString().padLeft(2, '0')}';
      final endFormatted =
          '${filter.endDate.year.toString().padLeft(4, '0')}-${filter.endDate.month.toString().padLeft(2, '0')}-${filter.endDate.day.toString().padLeft(2, '0')}';

      final queryParams = <String, dynamic>{
        'filter_type': filter.dateFilterType.value,
        'start_date': startFormatted,
        'end_date': endFormatted,
      };

      if (filter.userId != null && filter.userId! > 0) {
        queryParams['user_id'] = filter.userId;
      }

      final response = await _apiClient.get(
        ApiEndpoints.reportsSummary,
        queryParams: queryParams,
      );

      if (response is Map && response['data'] is Map) {
        final data = response['data'] as Map<String, dynamic>;
        return TaskReportSummary.fromJson(data, filter);
      }

      throw ApiException(message: 'استجابة تقرير غير متوقعة من الخادم');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'تعذر جلب التقرير: ${e.toString()}');
    }
  }

  @override
  Future<Uint8List> generatePdfReport(TaskReportSummary report) {
    return _pdfDelegate.generatePdfReport(report);
  }

  @override
  Future<void> exportAndDownloadReport(
    TaskReportSummary report,
    BuildContext context,
  ) {
    return _pdfDelegate.exportAndDownloadReport(report, context);
  }
}

/// In-Memory Mock Implementation calculating live statistics dynamically from TaskModel,
/// saving the PDF file locally into Android MediaStore/Downloads with sanitized employee name,
/// and providing instant "Open File" and "Share" options.
class MockReportService implements ReportService {
  final TaskService _taskService;
  static const MethodChannel _mediaStoreChannel = MethodChannel(
    'com.example.yansabia_tasks/media_store',
  );

  MockReportService({TaskService? taskService})
    : _taskService = taskService ?? LaravelTaskService();

  @override
  Future<TaskReportSummary> generateReport(ReportFilter filter) async {
    await Future.delayed(const Duration(milliseconds: 150));

    final allTasks = await _taskService.getTasks(userId: filter.userId);

    // Dynamically filter tasks whose start_date falls within the filter range
    final filtered = allTasks.where((t) {
      final taskDate = DateTime(
        t.startDate.year,
        t.startDate.month,
        t.startDate.day,
      );
      final start = DateTime(
        filter.startDate.year,
        filter.startDate.month,
        filter.startDate.day,
      );
      final end = DateTime(
        filter.endDate.year,
        filter.endDate.month,
        filter.endDate.day,
        23,
        59,
        59,
      );
      return (taskDate.isAfter(start) || taskDate.isAtSameMomentAs(start)) &&
          (taskDate.isBefore(end) || taskDate.isAtSameMomentAs(end));
    }).toList();

    return TaskReportSummary.fromTasks(filter: filter, taskList: filtered);
  }

  /// Formats explicit, detailed report period text for the PDF header
  static String formatDetailedPeriodHeader(ReportFilter filter) {
    final startStr =
        '${filter.startDate.year}/${filter.startDate.month.toString().padLeft(2, '0')}/${filter.startDate.day.toString().padLeft(2, '0')}';
    final endStr =
        '${filter.endDate.year}/${filter.endDate.month.toString().padLeft(2, '0')}/${filter.endDate.day.toString().padLeft(2, '0')}';

    switch (filter.dateFilterType) {
      case DateFilterType.weekly:
        return 'الفترة: أسبوعي (من $startStr إلى $endStr)';
      case DateFilterType.monthly:
        final monthName =
            ReportDateUtils.gregorianMonthsArabic[filter.startDate.month - 1];
        return 'الفترة: شهري — $monthName ${filter.startDate.year} (من $startStr إلى $endStr)';
      case DateFilterType.yearly:
        return 'الفترة: سنوي — عام ${filter.startDate.year} (من $startStr إلى $endStr)';
      case DateFilterType.custom:
        return 'الفترة: مخصص (من $startStr إلى $endStr)';
    }
  }

  /// Safely sanitizes input string for Android and desktop file names
  static String sanitizeFileName(String input) {
    var clean = input.trim().replaceAll(RegExp(r'[\s/\\?%*:|"<>]+'), '_');
    clean = clean.replaceAll(RegExp(r'_+'), '_');
    clean = clean.replaceAll(RegExp(r'^_+|_+$'), '');
    return clean.isNotEmpty ? clean : 'employee';
  }

  @override
  Future<Uint8List> generatePdfReport(TaskReportSummary report) async {
    final pdf = pw.Document();

    // Load Arabic font with proper RTL shaping
    pw.Font baseFont;
    pw.Font boldFont;

    try {
      baseFont = await PdfGoogleFonts.cairoRegular();
      boldFont = await PdfGoogleFonts.cairoBold();
    } catch (_) {
      try {
        baseFont = await PdfGoogleFonts.amiriRegular();
        boldFont = await PdfGoogleFonts.amiriBold();
      } catch (_) {
        baseFont = pw.Font.helvetica();
        boldFont = pw.Font.helveticaBold();
      }
    }

    final theme = pw.ThemeData.withFont(base: baseFont, bold: boldFont);

    const primaryColor = PdfColor.fromInt(0xFF0F6848);
    const accentColor = PdfColor.fromInt(0xFF8B1D2C);
    const lightBgColor = PdfColor.fromInt(0xFFF8FAF9);
    const greyBorder = PdfColor.fromInt(0xFFE2E8F0);

    final now = DateTime.now();
    final todayFormatted =
        '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
    final detailedPeriod = formatDetailedPeriodHeader(report.filter);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        textDirection: pw.TextDirection.rtl,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // 1. Header Banner with overflow-proof columns for title and date/period
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: lightBgColor,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
                border: pw.Border.all(color: greyBorder, width: 1),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  // Right side in RTL (Organization Title & Subtitle)
                  pw.Expanded(
                    flex: 5,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'مؤسسة ينابيع الخير - تقرير إنجاز المهام',
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontSize: 15,
                            fontWeight: pw.FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          'نظام إدارة وتتبع المهام والتقارير الدورية للموظفين',
                          textDirection: pw.TextDirection.rtl,
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 14),

                  // Left side in RTL (Date & Detailed Period wrapped cleanly with zero clipping)
                  pw.Expanded(
                    flex: 5,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'تاريخ التقرير: $todayFormatted',
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.left,
                          style: const pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          detailedPeriod,
                          textDirection: pw.TextDirection.rtl,
                          textAlign: pw.TextAlign.left,
                          softWrap: true,
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 14),

            // 2. Employee & Department Info
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      border: pw.Border.all(color: greyBorder),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(8),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'الموظف:',
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        pw.Text(
                          report.filter.userName ?? 'م. أحمد الكعبي',
                          textDirection: pw.TextDirection.rtl,
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      border: pw.Border.all(color: greyBorder),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(8),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'القسم:',
                          textDirection: pw.TextDirection.rtl,
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                        pw.Text(
                          'قسم تقنية المعلومات',
                          textDirection: pw.TextDirection.rtl,
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 14),

            // 3. Summary Statistics Cards Row
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
              decoration: pw.BoxDecoration(
                color: primaryColor,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildPdfStatItem(
                    'معدل الإنجاز',
                    '%${report.completionRate.toStringAsFixed(0)}',
                  ),
                  _buildPdfStatItem('إجمالي المهام', '${report.totalTasks}'),
                  _buildPdfStatItem('مهمة منجزة', '${report.completedTasks}'),
                  _buildPdfStatItem('قيد التنفيذ', '${report.inProgressTasks}'),
                  _buildPdfStatItem('لم تبدأ', '${report.notStartedTasks}'),
                ],
              ),
            ),

            pw.SizedBox(height: 18),

            // 4. Tasks Section Title
            pw.Text(
              'سجل المهام التفصيلي للفترة (${report.tasks.length} مهمة)',
              textDirection: pw.TextDirection.rtl,
              style: pw.TextStyle(
                fontSize: 13.5,
                fontWeight: pw.FontWeight.bold,
                color: primaryColor,
              ),
            ),

            pw.SizedBox(height: 10),

            // 5. Tasks Table strictly aligned for Arabic RTL:
            // The columns are reversed so index 0 renders on the far left (Start Date)
            // and the rightmost column on the page is # (Task serial number).
            // When reading from right to left: [# | عنوان المهمة والوصف | الأولوية | الحالة | تاريخ البدء]
            if (report.tasks.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(24),
                alignment: pw.Alignment.center,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: greyBorder),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(8),
                  ),
                ),
                child: pw.Text(
                  'لا توجد مهام مسجلة ضمن هذه الفترة الزمنية المختارة',
                  textDirection: pw.TextDirection.rtl,
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.grey600,
                  ),
                ),
              )
            else
              pw.Table(
                border: pw.TableBorder.all(color: greyBorder, width: 0.5),
                columnWidths: const {
                  0: pw.FlexColumnWidth(2.2), // تاريخ البدء (Far Left)
                  1: pw.FlexColumnWidth(2.0), // الحالة
                  2: pw.FlexColumnWidth(2.0), // الأولوية
                  3: pw.FlexColumnWidth(5.2), // عنوان المهمة والوصف
                  4: pw.FlexColumnWidth(0.8), // # (Far Right)
                },
                children: [
                  // Table Header: col 0 is far left, col 4 is far right
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: lightBgColor),
                    children: [
                      _buildTableCell(
                        'تاريخ البدء',
                        isHeader: true,
                        alignment: pw.Alignment.center,
                      ),
                      _buildTableCell(
                        'الحالة',
                        isHeader: true,
                        alignment: pw.Alignment.center,
                      ),
                      _buildTableCell(
                        'الأولوية',
                        isHeader: true,
                        alignment: pw.Alignment.center,
                      ),
                      _buildTableCell(
                        'عنوان المهمة والوصف',
                        isHeader: true,
                        alignment: pw.Alignment.centerRight,
                      ),
                      _buildTableCell(
                        '#',
                        isHeader: true,
                        alignment: pw.Alignment.center,
                      ),
                    ],
                  ),
                  // Table Data Rows
                  ...report.tasks.asMap().entries.map((entry) {
                    final index = entry.key + 1;
                    final task = entry.value;
                    final taskDateFormatted =
                        '${task.startDate.year}/${task.startDate.month.toString().padLeft(2, '0')}/${task.startDate.day.toString().padLeft(2, '0')}';
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(
                        color: entry.key.isEven
                            ? PdfColors.white
                            : lightBgColor,
                      ),
                      children: [
                        // Col 0 (Far Left): تاريخ البدء
                        _buildTableCell(
                          taskDateFormatted,
                          alignment: pw.Alignment.center,
                        ),
                        // Col 1: الحالة
                        _buildTableCell(
                          task.status.arabicLabel,
                          alignment: pw.Alignment.center,
                        ),
                        // Col 2: الأولوية
                        _buildTableCell(
                          task.priority.arabicLabel,
                          alignment: pw.Alignment.center,
                        ),
                        // Col 3: عنوان المهمة والوصف
                        pw.Container(
                          alignment: pw.Alignment.centerRight,
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 6,
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                task.title,
                                textDirection: pw.TextDirection.rtl,
                                textAlign: pw.TextAlign.right,
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                              if (task.description != null &&
                                  task.description!.isNotEmpty) ...[
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  task.description!,
                                  textDirection: pw.TextDirection.rtl,
                                  textAlign: pw.TextAlign.right,
                                  style: const pw.TextStyle(
                                    fontSize: 8.5,
                                    color: PdfColors.grey700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Col 4 (Far Right): #
                        _buildTableCell(
                          '$index',
                          alignment: pw.Alignment.center,
                        ),
                      ],
                    );
                  }),
                ],
              ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildPdfStatItem(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          textDirection: pw.TextDirection.rtl,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          textDirection: pw.TextDirection.rtl,
          style: const pw.TextStyle(color: PdfColors.white, fontSize: 9),
        ),
      ],
    );
  }

  pw.Widget _buildTableCell(
    String text, {
    bool isHeader = false,
    pw.Alignment alignment = pw.Alignment.centerRight,
  }) {
    return pw.Container(
      alignment: alignment,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: pw.Text(
        text,
        textDirection: pw.TextDirection.rtl,
        textAlign: pw.TextAlign.right,
        style: pw.TextStyle(
          fontSize: isHeader ? 10 : 9.5,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.black : PdfColors.grey800,
        ),
      ),
    );
  }

  @override
  Future<void> exportAndDownloadReport(
    TaskReportSummary report,
    BuildContext context,
  ) async {
    try {
      // 1. Generate the PDF bytes
      final bytes = await generatePdfReport(report);
      final employeeName = sanitizeFileName(
        report.filter.userName ?? 'احمد_الكعبي',
      );
      final periodType = report.filter.dateFilterType.value;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename =
          'yanabi_report_${employeeName}_${periodType}_$timestamp.pdf';

      // 2. Save locally into Android Downloads (via MediaStore) or desktop downloads
      String savedPath = '';

      if (Platform.isAndroid) {
        try {
          final result = await _mediaStoreChannel.invokeMethod<String>(
            'saveToDownloads',
            {'bytes': bytes, 'fileName': filename},
          );
          if (result != null && result.isNotEmpty) {
            savedPath = result;
          }
        } catch (_) {}
      }

      // Fallback for Windows/macOS/iOS or if Android MethodChannel fails
      if (savedPath.isEmpty) {
        try {
          Directory? targetDirectory;
          if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
            targetDirectory =
                await getDownloadsDirectory() ??
                await getApplicationDocumentsDirectory();
          } else {
            targetDirectory = await getApplicationDocumentsDirectory();
          }

          if (targetDirectory != null) {
            final file = File('${targetDirectory.path}/$filename');
            await file.writeAsBytes(bytes);
            savedPath = file.path;
          }
        } catch (_) {}
      }

      if (!context.mounted) return;

      // 3. Show Success Dialog with exact saved filename/path, "Open File", and "Share" options
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF16A34A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'تم حفظ التقرير بنجاح',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تم تنزيل التقرير وحفظه في مجلد التنزيلات (Downloads) بجهازك، ويمكنك الوصول إليه مباشرة من مدير الملفات:',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: Color(0xFF475569),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.folder_open_outlined,
                      size: 18,
                      color: Color(0xFF0F6848),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        savedPath.isNotEmpty ? savedPath : filename,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          color: Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                        ),
                        textDirection: TextDirection.ltr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'إغلاق',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F6848),
                side: const BorderSide(color: Color(0xFF0F6848)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Printing.sharePdf(bytes: bytes, filename: filename);
              },
              icon: const Icon(Icons.share_rounded, size: 16),
              label: const Text(
                'مشاركة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F6848),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
              onPressed: () async {
                Navigator.of(ctx).pop();
                if (savedPath.isNotEmpty) {
                  try {
                    final result = await OpenFilex.open(savedPath);
                    if (result.type != ResultType.done) {
                      await Printing.layoutPdf(onLayout: (_) => bytes);
                    }
                  } catch (_) {
                    await Printing.layoutPdf(onLayout: (_) => bytes);
                  }
                } else {
                  await Printing.layoutPdf(onLayout: (_) => bytes);
                }
              },
              icon: const Icon(
                Icons.remove_red_eye_outlined,
                color: Colors.white,
                size: 16,
              ),
              label: const Text(
                'فتح الملف',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذر حفظ تقرير PDF: $e',
              style: const TextStyle(fontFamily: 'Cairo'),
            ),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }
}
