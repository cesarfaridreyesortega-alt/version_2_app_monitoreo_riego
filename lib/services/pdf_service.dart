import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class PdfService {
  static Future<void> generateAndPrintReport(List<Map<String, dynamic>> data) async {
    final pdf = pw.Document();

    // Formato de fechas seguro sin depender de inicialización del `intl` locale
    final now = DateTime.now();
    final meses = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
    final mesTexto = meses[now.month - 1];
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    // Calc stats
    double sum = 0;
    double maxHum = 0;
    double minHum = 100;

    for (var row in data) {
       final val = row['humidity_percent'] as double;
       sum += val;
       if (val > maxHum) maxHum = val;
       if (val < minHum) minHum = val;
    }
    double avgHum = data.isNotEmpty ? sum / data.length : 0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('Reporte Mensual de Humedad', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 10),
              pw.Text('Mes: $mesTexto ${now.year}', style: pw.TextStyle(fontSize: 18)),
              pw.Text('Generado el: ${dateFormat.format(now)}', style: pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 30),
              pw.Text('Estadísticas Generales', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.Text('Lecturas totales: ${data.length}'),
              pw.Text('Humedad Promedio: ${avgHum.toStringAsFixed(1)}%'),
              pw.Text('Humedad Máxima: ${maxHum.toStringAsFixed(1)}%'),
              pw.Text('Humedad Mínima: ${minHum.toStringAsFixed(1)}%'),
              pw.SizedBox(height: 30),
              pw.Text('Últimas Lecturas Registradas', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Divider(),
              pw.TableHelper.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Fecha y Hora', 'Humedad (%)', 'Valor ADC'],
                  ...data.take(30).map((row) {
                    final date = DateTime.parse(row['timestamp']);
                    return [
                      dateFormat.format(date),
                      (row['humidity_percent'] as double).toStringAsFixed(1),
                      row['humidity_adc'].toString(),
                    ];
                  }).toList(),
                ],
              ),
              pw.SizedBox(height: 20),
              if (data.length > 30)
                pw.Text('* Se muestran únicamente las últimas 30 lecturas por espacio.', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'Reporte_Mensual_Riego_${now.month}_${now.year}.pdf',
    );
  }
}
