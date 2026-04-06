import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../../shared/models/models.dart';

/// Service to handle generation of premium, minimalistic PDF and CSV reports.
/// Optimized for the Stitch Design System with subtle Apple-inspired aesthetics.
class ReportService {
  /// Generates a premium, high-quality PDF of the Daily Substitution plan.
  /// Optimized for small file sizes and modern typography.
  Future<Uint8List> generateSubstitutionReport({
    required String schoolName,
    required DateTime date,
    required List<SubstitutionEntry> slots,
    required Map<String, String> teacherNames,
  }) async {
    final pdf = pw.Document();
    
    // Custom Helvetica fonts for the SF Pro look and small file size
    final regular = pw.Font.helvetica();
    final bold = pw.Font.helveticaBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          // Header: Elegant Minimalism
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(schoolName.toUpperCase(), 
                    style: pw.TextStyle(
                      font: bold, 
                      fontSize: 10, 
                      letterSpacing: 2, 
                      color: PdfColors.grey700
                    )),
                  pw.SizedBox(height: 4),
                  pw.Text('Daily Routine Update', 
                    style: pw.TextStyle(
                      font: bold, 
                      fontSize: 24, 
                      color: PdfColors.blueGrey900
                    )),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                   pw.Text('${date.day}/${date.month}/${date.year}', 
                     style: pw.TextStyle(font: regular, fontSize: 12, color: PdfColors.grey600)),
                   pw.SizedBox(height: 4),
                   pw.Text('STATUS: FINAL', style: pw.TextStyle(font: bold, fontSize: 8, color: PdfColors.green700)),
                ],
              ),
            ],
          ),
          
          pw.SizedBox(height: 40),
          pw.Divider(thickness: 0.5, color: PdfColors.grey300),
          pw.SizedBox(height: 20),
          
          // Table of Substitutions with Color-coded metadata
          pw.Table(
            columnWidths: {
              0: const pw.FixedColumnWidth(60),
              1: const pw.FixedColumnWidth(80),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
            },
            children: [
              // Header Row
              pw.TableRow(
                children: [
                  _tableHeader('TIME', bold),
                  _tableHeader('CLASS', bold),
                  _tableHeader('ASSIGNED FACULTY', bold),
                  _tableHeader('ROOM / NOTES', bold),
                ],
              ),
              // Data Rows
              ...slots.map((s) => pw.TableRow(
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey100, width: 0.5)),
                ),
                children: [
                  _tableCell(s.periodId, regular),
                  _tableCell(s.classId, bold),
                  // Faculty Name in Royal Blue
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 12),
                    child: pw.Text(
                      teacherNames[s.assignedTeacherId] ?? 'UNASSIGNED',
                      style: pw.TextStyle(font: bold, fontSize: 11, color: PdfColors.blue700),
                    ),
                  ),
                  // Room Number in Slate Grey
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 12),
                    child: pw.Text(
                      'ROOM ${s.periodId.replaceAll(RegExp(r'[^0-9]'), '')}', // Mock room derivation
                      style: pw.TextStyle(font: regular, fontSize: 10, color: PdfColors.grey500),
                    ),
                  ),
                ],
              )),
            ],
          ),
          
          pw.SizedBox(height: 60),
          pw.Center(
            child: pw.Text('Report Generated via EduSchedule Intelligence', 
              style: pw.TextStyle(font: regular, fontSize: 8, color: PdfColors.grey400)),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  /// Export the substitution report as a high-quality, crisp Image (PNG).
  /// Uses a high DPI (300) to ensure text remains sharp on zoom.
  Future<Uint8List> generateSubstitutionImage(Uint8List pdfBytes) async {
    final images = await Printing.raster(pdfBytes, pages: [0], dpi: 300).toList();
    if (images.isEmpty) throw Exception('Failed to rasterize PDF');
    
    // Convert the first page to PNG
    return images.first.toPng();
  }

  /// Share a report via native apps (WhatsApp, etc.)
  Future<void> shareReport(Uint8List bytes, String fileName, {bool isImage = false}) async {
    final tempDir = await getTemporaryDirectory();
    final ext = isImage ? 'png' : 'pdf';
    final file = File('${tempDir.path}/$fileName.$ext');
    await file.writeAsBytes(bytes);
    
    await Share.shareXFiles([XFile(file.path)], text: 'Daily Substitution Plan.');
  }

  pw.Widget _tableHeader(String label, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Text(label, style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500, letterSpacing: 1)),
    );
  }

  pw.Widget _tableCell(String value, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 12),
      child: pw.Text(value, style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.grey900)),
    );
  }

  /// Generates a CSV export of the Faculty directory.
  String generateFacultyCsv(List<Teacher> teachers) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Name,Email,Status,Department');
    for (var t in teachers) {
      buffer.writeln('${t.id},${t.name},${t.email ?? ""},${t.status},${t.department ?? "General"}');
    }
    return buffer.toString();
  }
}
