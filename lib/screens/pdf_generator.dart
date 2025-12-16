// lib/pdf_generator.dart
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';

class PdfGenerator {
  static Future<void> generateCertificate({
    required BuildContext context,
    required String playerName,
    required int totalScore,
    String level = "بطل بيئي متميز", // يمكنك تغييره حسب النقاط
  }) async {
    final pdf = pw.Document();

    // تحميل خط عربي (اختياري لاحقًا إذا تحب خط أجمل)
    // final font = pw.Font.ttf(await rootBundle.load("assets/fonts/Tajawal-Regular.ttf"));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                // العنوان الكبير
                pw.Text(
                  "شهادة تفوق بيئي",
                  style: pw.TextStyle(
                    fontSize: 42,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.green800,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  "بسم الله الرحمن الرحيم",
                  style: const pw.TextStyle(fontSize: 18),
                ),
                pw.SizedBox(height: 40),

                // الإطار الجميل
                pw.Container(
                  padding: const pw.EdgeInsets.all(30),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(width: 5, color: PdfColors.green),
                    borderRadius: pw.BorderRadius.circular(20),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        "يُشهد بأن الطفل(ة)",
                        style: const pw.TextStyle(fontSize: 26),
                      ),
                      pw.SizedBox(height: 15),
                      pw.Text(
                        playerName,
                        style: pw.TextStyle(
                          fontSize: 36,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green700,
                        ),
                      ),
                      pw.SizedBox(height: 20),
                      pw.Text(
                        "قد أكمل(ت) بنجاح ألعاب تطبيق البطل البيئي\nوحصل(ت) على درجة:",
                        style: const pw.TextStyle(fontSize: 24),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        "$totalScore / 1000",
                        style: pw.TextStyle(
                          fontSize: 40,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pw.SizedBox(height: 15),
                      pw.Text(
                        "المستوى: $level",
                        style: pw.TextStyle(fontSize: 26, color: PdfColors.green),
                      ),
                      pw.SizedBox(height: 30),
                      pw.Text(
                        "التاريخ: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
                        style: const pw.TextStyle(fontSize: 20),
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 50),
                pw.Text(
                  "البطل البيئي - تونس 🌍",
                  style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 10),
                pw.Text("معًا من أجل كوكب أخضر", style: const pw.TextStyle(fontSize: 18)),
              ],
            ),
          ); // Center
        },
      ),
    );

    try {
      // حفظ الملف في مجلد التحميلات
      final directory = await getExternalStorageDirectory();
      final fileName = "شهادة_تفوق_$playerName.pdf";
      final file = File("${directory!.path}/$fileName");

      await file.writeAsBytes(await pdf.save());

      // فتح الملف تلقائيًا
      await OpenFile.open(file.path);

      // رسالة نجاح
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("تم إنشاء الشهادة وحفظها في التحميلات!"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 4),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("خطأ في إنشاء الشهادة: $e"), backgroundColor: Colors.red),
      );
    }
  }
}