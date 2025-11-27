import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/task.dart';
import 'task_service.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

class ExportService {
  final TaskService _taskService = TaskService();

  Future<String> exportToCSV() async {
    try {

      final tasksSnapshot = await _taskService.getAllTasks().first;
      final tasks = tasksSnapshot;

      final List<List<dynamic>> csvData = [
        [
          'Title',
          'Description',
          'Due Date',
          'Completed',
          'Repeat Type',
          'Progress',
          'Subtasks Count',
          'Created At',
        ],
      ];

      for (var task in tasks) {
        csvData.add([
          task.title,
          task.description,
          DateFormat('yyyy-MM-dd HH:mm').format(task.dueDate),
          task.completed ? 'Yes' : 'No',
          task.repeatType ?? 'None',
          '${(task.progress * 100).toInt()}%',
          task.subtasks.length,
          DateFormat('yyyy-MM-dd HH:mm').format(task.createdAt),
        ]);
      }

      final csvString = const ListToCsvConverter().convert(csvData);

      if (kIsWeb) {

        return csvString;
      } else {

        final directory = await _getDirectory();
        final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        final file = File('${directory.path}/tasks_export_$timestamp.csv');
        await file.writeAsString(csvString);
        return file.path;
      }
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }

  Future<String> exportToPDF() async {
    try {

      final tasksSnapshot = await _taskService.getAllTasks().first;
      final tasks = tasksSnapshot;

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [

              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Task Management Export',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      DateFormat('yyyy-MM-dd').format(DateTime.now()),
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatBox('Total Tasks', '${tasks.length}'),
                    _buildStatBox(
                      'Completed',
                      '${tasks.where((t) => t.completed).length}',
                    ),
                    _buildStatBox(
                      'Pending',
                      '${tasks.where((t) => !t.completed).length}',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              ...tasks.map((task) => _buildTaskCard(task)),
            ];
          },
        ),
      );

      if (kIsWeb) {

        final pdfBytes = await pdf.save();
        return pdfBytes.toString();
      } else {

        final directory = await _getDirectory();
        final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        final file = File('${directory.path}/tasks_export_$timestamp.pdf');
        await file.writeAsBytes(await pdf.save());
        return file.path;
      }
    } catch (e) {
      throw Exception('Failed to export PDF: $e');
    }
  }

  pw.Widget _buildStatBox(String label, String value) {
    return pw.Column(
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          label,
          style: pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  pw.Widget _buildTaskCard(Task task) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 15),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(
          color: task.completed ? PdfColors.green : PdfColors.grey400,
          width: 1,
        ),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  task.title,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    decoration: task.completed
                        ? pw.TextDecoration.lineThrough
                        : pw.TextDecoration.none,
                  ),
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: pw.BoxDecoration(
                  color: task.completed
                      ? PdfColors.green100
                      : PdfColors.orange100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
                ),
                child: pw.Text(
                  task.completed ? 'Completed' : 'Pending',
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: task.completed
                        ? PdfColors.green900
                        : PdfColors.orange900,
                  ),
                ),
              ),
            ],
          ),
          if (task.description.isNotEmpty) ...[
            pw.SizedBox(height: 5),
            pw.Text(
              task.description,
              style: pw.TextStyle(fontSize: 12),
            ),
          ],
          pw.SizedBox(height: 8),
          pw.Row(
            children: [
              pw.Text(
                'Due: ${DateFormat('MMM dd, yyyy HH:mm').format(task.dueDate)}',
                style: pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(width: 20),
              if (task.repeatType != null && task.repeatType != 'none')
                pw.Text(
                  'Repeat: ${task.repeatType}',
                  style: pw.TextStyle(fontSize: 10),
                ),
              pw.Spacer(),
              if (task.subtasks.isNotEmpty)
                pw.Text(
                  'Progress: ${(task.progress * 100).toInt()}%',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<Directory> _getDirectory() async {
    if (kIsWeb) {
      throw Exception('Directory operations not supported on web');
    }
    if (Platform.isAndroid || Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      return directory;
    } else {

      final directory = await getTemporaryDirectory();
      return directory;
    }
  }

  void _downloadFileWeb(Uint8List bytes, String fileName) {
    if (kIsWeb) {
      try {

        final blob = html.Blob([bytes]);
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..setAttribute('download', fileName)
          ..click();
        html.Url.revokeObjectUrl(url);
      } catch (e) {
        throw Exception('Failed to download file on web: $e');
      }
    }
  }

  Future<void> exportAndShareCSV() async {
    try {
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'tasks_export_$timestamp.csv';

      final tasksSnapshot = await _taskService.getAllTasks().first;
      final tasks = tasksSnapshot;

      final List<List<dynamic>> csvData = [
        [
          'Title',
          'Description',
          'Due Date',
          'Completed',
          'Repeat Type',
          'Progress',
          'Subtasks Count',
          'Created At',
        ],
      ];

      for (var task in tasks) {
        csvData.add([
          task.title,
          task.description,
          DateFormat('yyyy-MM-dd HH:mm').format(task.dueDate),
          task.completed ? 'Yes' : 'No',
          task.repeatType ?? 'None',
          '${(task.progress * 100).toInt()}%',
          task.subtasks.length,
          DateFormat('yyyy-MM-dd HH:mm').format(task.createdAt),
        ]);
      }

      final csvString = const ListToCsvConverter().convert(csvData);
      
      if (kIsWeb) {

        final bytes = Uint8List.fromList(csvString.codeUnits);
        _downloadFileWeb(bytes, fileName);
      } else {

        try {
          final directory = await _getDirectory();
          final file = File('${directory.path}/$fileName');
          await file.writeAsString(csvString);
          final xFile = XFile(file.path, name: fileName);
          await Share.shareXFiles([xFile], text: 'Task Management Export');
        } catch (e) {

          await Share.share(csvString, subject: 'Task Export: $fileName');
        }
      }
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }

  Future<void> exportAndSharePDF() async {
    try {

      final tasksSnapshot = await _taskService.getAllTasks().first;
      final tasks = tasksSnapshot;

      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Task Management Export',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      DateFormat('yyyy-MM-dd').format(DateTime.now()),
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatBox('Total Tasks', '${tasks.length}'),
                    _buildStatBox(
                      'Completed',
                      '${tasks.where((t) => t.completed).length}',
                    ),
                    _buildStatBox(
                      'Pending',
                      '${tasks.where((t) => !t.completed).length}',
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              ...tasks.map((task) => _buildTaskCard(task)),
            ];
          },
        ),
      );
      
      final pdfBytes = await pdf.save();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'tasks_export_$timestamp.pdf';
      
      if (kIsWeb) {

        _downloadFileWeb(pdfBytes, fileName);
      } else {

        try {
          final directory = await _getDirectory();
          final file = File('${directory.path}/$fileName');
          await file.writeAsBytes(pdfBytes);
          final xFile = XFile(file.path, name: fileName);
          await Share.shareXFiles([xFile], text: 'Task Management Export');
        } catch (e) {

          try {
            final xFile = XFile.fromData(
              pdfBytes,
              mimeType: 'application/pdf',
              name: fileName,
            );
            await Share.shareXFiles([xFile], text: 'Task Management Export');
          } catch (e2) {
            throw Exception('Failed to share PDF: $e2');
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to export PDF: $e');
    }
  }
}
