import 'package:medicare_app/core/pdf/pdf_parts.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/prescriptions/models/prescription.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> downloadPrescriptionPdf(Prescription rx) async {
  final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        pdfHeader(
          'Prescription #${rx.id}',
          'Visit date: ${fullDate(rx.visitDate)}',
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pdfBlock('Doctor', [
                rx.doctorName,
                rx.specialization,
                if (rx.qualifications.isNotEmpty) rx.qualifications,
              ]),
            ),
            pw.Expanded(
              child: pdfBlock('Patient', [
                rx.patientName,
                if (rx.patientDetails.isNotEmpty) rx.patientDetails,
              ]),
            ),
          ],
        ),
        pw.SizedBox(height: 20),
        pw.Text(
          'Rx',
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pdfTable(
          ['#', 'Medicine', 'Dose', 'Frequency', 'Duration', 'Qty'],
          [
            for (final (i, item) in rx.items.indexed)
              [
                '${i + 1}',
                item.medicineName,
                item.dose,
                item.frequency,
                item.duration,
                '${item.quantity}',
              ],
          ],
          align: {0: pw.Alignment.center, 5: pw.Alignment.center},
        ),
        if (rx.notes.isNotEmpty) ...[
          pw.SizedBox(height: 20),
          pw.Text('Advice', style: bold),
          pw.SizedBox(height: 4),
          pw.Text(rx.notes),
        ],
        pw.SizedBox(height: 48),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Column(
            children: [
              pw.Container(width: 160, height: 0.8, color: PdfColors.grey700),
              pw.SizedBox(height: 4),
              pw.Text(rx.doctorName),
            ],
          ),
        ),
      ],
    ),
  );
  await Printing.sharePdf(
    bytes: await doc.save(),
    filename: 'prescription-${rx.id}.pdf',
  );
}
