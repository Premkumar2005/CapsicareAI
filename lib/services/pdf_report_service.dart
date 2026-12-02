import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/disease_info.dart';
import '../models/scan_record.dart';
import 'scan_history_database.dart';

class PdfReportService {
  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  static String _safeLatin(String text, String fallback) {
    final sanitized = text.replaceAll(RegExp(r'[^\x00-\x7F]'), '').trim();
    return sanitized.isNotEmpty ? sanitized : fallback;
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${_twoDigits(local.day)}/${_twoDigits(local.month)}/${local.year} '
        '${_twoDigits(local.hour)}:${_twoDigits(local.minute)}';
  }

  static pw.Widget _bulletSection(
    String title,
    List<String> items,
    PdfColor headerColor,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: headerColor,
            ),
          ),
        ),
        pw.SizedBox(height: 6),
        ...items.map(
          (item) => pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4, left: 6),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  margin: const pw.EdgeInsets.only(top: 4, right: 6),
                  width: 4,
                  height: 4,
                  decoration: pw.BoxDecoration(
                    color: headerColor,
                    shape: pw.BoxShape.circle,
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    item,
                    style: const pw.TextStyle(fontSize: 9, lineSpacing: 2),
                  ),
                ),
              ],
            ),
          ),
        ),
        pw.SizedBox(height: 8),
      ],
    );
  }

  static Future<Uint8List> generateReport(
    ScanRecord record, {
    FarmerProfile? profile,
  }) async {
    final pdf = pw.Document();
    final info = DiseaseInfo.fromLabel(record.label);
    final farmer = profile ?? await ScanHistoryDatabase.instance.getProfile();
    final leafImage = pw.MemoryImage(record.imageBytes);
    final pw.MemoryImage? heatmapImage =
        record.heatmapBytes != null ? pw.MemoryImage(record.heatmapBytes!) : null;

    final isHealthy = record.label == 'Healthy';
    final primaryColor = isHealthy ? PdfColors.green800 : PdfColors.orange900;
    final scoreStr = '${(record.score * 100).toStringAsFixed(1)}%';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) {
          return pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'CAPSICARE AI',
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                      pw.Text(
                        'Smart Capsicum Crop Health Advisory Report',
                        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Report ID: #CS-${record.id.toString().padLeft(4, '0')}',
                        style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text(
                        'Date: ${_formatDate(record.date)}',
                        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                      ),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 1, color: PdfColors.green700),
              pw.SizedBox(height: 6),
            ],
          );
        },
        footer: (context) {
          return pw.Column(
            children: [
              pw.Divider(thickness: 0.5, color: PdfColors.grey400),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'CapsiCare AI - Offline MobileNetV2 & Explainable CAM Intelligence',
                    style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600),
                  ),
                  pw.Text(
                    'Page ${context.pageNumber} of ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600),
                  ),
                ],
              ),
            ],
          );
        },
        build: (context) => [
          // Farmer & Farm Details Bar
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Farmer: ${_safeLatin(farmer.farmerName, 'Registered Farmer')}',
                    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    'Farm: ${_safeLatin(farmer.farmName, 'Capsicum Farm')}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    'Location: ${_safeLatin(farmer.location, 'Karnataka, India')}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
                pw.Text(
                  'Crop Age: ${farmer.cropAgeWeeks} wks',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // Diagnostic Summary Box
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: isHealthy ? PdfColors.green50 : PdfColors.orange50,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: primaryColor, width: 1.5),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'AI PREDICTED CLASSIFICATION',
                        style: pw.TextStyle(
                          fontSize: 8,
                          letterSpacing: 0.8,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        info.title,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                      pw.Text(
                        info.scientificName,
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontStyle: pw.FontStyle.italic,
                          color: PdfColors.grey800,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        info.overview,
                        style: const pw.TextStyle(fontSize: 8.5, lineSpacing: 2),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 14),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: primaryColor),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Confidence',
                        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                      ),
                      pw.Text(
                        scoreStr,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      pw.Text(
                        record.confidenceTier.toUpperCase(),
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          fontWeight: pw.FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Leaf Images: Original vs Explainable AI Heatmap
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'Original Scanned Leaf',
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 4),
                    pw.ClipRRect(
                      horizontalRadius: 6,
                      verticalRadius: 6,
                      child: pw.Image(leafImage, height: 140, fit: pw.BoxFit.cover),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'Explainable AI Heatmap (CAM)',
                      style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 4),
                    pw.ClipRRect(
                      horizontalRadius: 6,
                      verticalRadius: 6,
                      child: heatmapImage != null
                          ? pw.Image(heatmapImage, height: 140, fit: pw.BoxFit.cover)
                          : pw.Container(
                              height: 140,
                              color: PdfColors.grey200,
                              alignment: pw.Alignment.center,
                              child: pw.Text(
                                'Heatmap visualization\nnot attached to this scan',
                                textAlign: pw.TextAlign.center,
                                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),

          // Symptoms & Favorable Conditions
          _bulletSection(
            '1. IDENTIFIED SYMPTOMS TO VERIFY IN FIELD',
            info.symptoms,
            PdfColors.green800,
          ),

          pw.Container(
            padding: const pw.EdgeInsets.all(6),
            margin: const pw.EdgeInsets.only(bottom: 8),
            decoration: pw.BoxDecoration(
              color: PdfColors.amber50,
              borderRadius: pw.BorderRadius.circular(4),
              border: pw.Border.all(color: PdfColors.amber300),
            ),
            child: pw.Row(
              children: [
                pw.Text(
                  'Favorable Weather Conditions: ',
                  style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
                ),
                pw.Expanded(
                  child: pw.Text(
                    info.favorableConditions,
                    style: const pw.TextStyle(fontSize: 8.5),
                  ),
                ),
              ],
            ),
          ),

          // Cultural Prevention
          _bulletSection(
            '2. CULTURAL & FIELD HYGIENE MEASURES',
            info.culturalPrevention,
            PdfColors.blue800,
          ),

          // Organic & Biological Control
          _bulletSection(
            '3. ORGANIC & BIOLOGICAL CONTROL OPTIONS',
            info.organicTreatments,
            PdfColors.teal800,
          ),

          // Chemical Management
          _bulletSection(
            '4. RECOMMENDED CHEMICAL MANAGEMENT (WITH DOSAGES)',
            info.chemicalTreatments,
            PdfColors.deepPurple800,
          ),

          // Agronomic Advisory Caution
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            margin: const pw.EdgeInsets.only(top: 6),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Official Disclaimer: ',
                  style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                ),
                pw.Expanded(
                  child: pw.Text(
                    '${info.caution} CapsiCare AI predictions are computer-vision aids and do not constitute certified plant pathology certificates. Always confirm with an agricultural officer or local Krishi Vigyan Kendra (KVK) before applying scheduled chemicals.',
                    style: const pw.TextStyle(fontSize: 7.5, lineSpacing: 2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<void> shareReport(ScanRecord record) async {
    final pdfBytes = await generateReport(record);
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'CapsiCare_Report_${record.label}_${record.id}.pdf',
    );
  }

  static Future<void> previewReport(ScanRecord record) async {
    final pdfBytes = await generateReport(record);
    await Printing.layoutPdf(
      onLayout: (format) async => pdfBytes,
      name: 'CapsiCare_Report_${record.label}_${record.id}.pdf',
    );
  }
}
