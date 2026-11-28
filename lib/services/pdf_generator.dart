import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/project_model.dart';

class PdfGenerator {
  static Future<Uint8List> generatePatternPdf(ProjectModel project, Uint8List imageBytes) async {
    final pdf = pw.Document();

    pw.Font? arabicFont;
    pw.Font? arabicBold;
    try {
      arabicFont = await PdfGoogleFonts.notoNaskhArabicRegular();
      arabicBold = await PdfGoogleFonts.notoNaskhArabicBold();
    } catch (_) {
      arabicFont = pw.Font.helvetica();
      arabicBold = pw.Font.helveticaBold();
    }

    final theme = pw.ThemeData.withFont(
      base: arabicFont,
      bold: arabicBold,
    );

    // Calculate A4 printable grid dimensions in cm (A4 is approx 21 x 29.7 cm)
    const double a4WidthCm = 19.0; // printable area
    const double a4HeightCm = 27.0;

    int cols = (project.widthCm / a4WidthCm).ceil();
    if (cols < 1) cols = 1;
    int rows = (project.heightCm / a4HeightCm).ceil();
    if (rows < 1) rows = 1;

    final image = pw.MemoryImage(imageBytes);

    // Add Cover / Summary Page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: theme,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('ورشة الأركت الذكية - Smart Scroll Saw Studio',
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.brown800)),
                  pw.Text('مقياس 1:1', style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(thickness: 2, color: PdfColors.brown),
              pw.SizedBox(height: 20),
              pw.Text('اسم المشروع: ${project.title}', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('الأبعاد الكلية: ${project.widthCm.toStringAsFixed(1)} سم × ${project.heightCm.toStringAsFixed(1)} سم',
                  style: const pw.TextStyle(fontSize: 16)),
              pw.Text('تقسيم الصفحات: ${cols} أعمدة × ${rows} صفوف (إجمالي ${cols * xCount(cols, rows)} صفحة A4)',
                  style: const pw.TextStyle(fontSize: 16)),
              pw.SizedBox(height: 15),
              pw.Container(
                padding: const EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.amber50,
                  border: pw.Border.all(color: PdfColors.amber300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('تعليمات القص:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                    pw.SizedBox(height: 5),
                    pw.Text('• تأكد من ضبط طابعة A4 على نسبة 100% (Actual Size) دون أي تصغير أو تكبير.', style: const pw.TextStyle(fontSize: 12)),
                    pw.Text('• استخدم علامات المحاذاة والقص لتجميع الأوراق معاً بدقة قبل لصقها على الخشب.', style: const pw.TextStyle(fontSize: 12)),
                    pw.Text('• لا تنسَ استخدام جسور الربط للحفاظ على تماسك الأجزاء الداخلية أثناء العمل بمنشار الأركت.', style: const pw.TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Expanded(
                child: pw.Center(
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400, width: 2),
                    ),
                    child: pw.Image(image, fit: pw.BoxChange.contain),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    // Add Grid Pages for Tiled A4 Printing
    int pageNum = 1;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            textDirection: pw.TextDirection.rtl,
            theme: theme,
            build: (context) {
              return pw.Column(
                children: [
                  // Header with alignment markers
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('مشروع: ${project.title} (صفحة ${pageNum} من ${cols * rows})',
                          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black)),
                        child: pw.Text('محاذاة عمود ${c + 1} - صف ${r + 1}', style: const pw.TextStyle(fontSize: 10)),
                      ),
                    ],
                  ),
                  pw.Divider(thickness: 1, color: PdfColors.black),
                  pw.SizedBox(height: 10),
                  // Tiled portion visualization
                  pw.Expanded(
                    child: pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.dashDot, width: 1),
                      ),
                      child: pw.Stack(
                        children: [
                          pw.Positioned.fill(
                            child: pw.Center(
                              child: pw.Text(
                                'شريحة الطباعة رقم [${r + 1} , ${c + 1}]',
                                style: const pw.TextStyle(color: PdfColors.grey400, fontSize: 18),
                              ),
                            ),
                          ),
                          pw.Center(
                            child: pw.Image(image, fit: pw.BoxChange.cover),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('✂ قصة مطابقة لعلامات المحاذاة', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                      pw.Text('ورشة الأركت الذكية', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                    ],
                  ),
                ],
              );
            },
          ),
        );
        pageNum++;
      }
    }

    return await pdf.save();
  }

  static int xCount(int c, int r) => c * r;
}
