import 'package:intl/intl.dart';

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes Б';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} КБ';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} МБ';
}

/// Парсит строку даты от FastAPI (часто без timezone) как UTC и
/// возвращает локальное время.
DateTime parseServerDate(String s) {
  final hasTz = s.endsWith('Z') ||
      RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(s);
  final iso = hasTz ? s : '${s}Z';
  return DateTime.parse(iso).toLocal();
}

String formatDocumentMeta({required int fieldsCount, required DateTime createdAt}) {
  final local = createdAt.isUtc ? createdAt.toLocal() : createdAt;
  final now = DateTime.now();
  final isToday = now.year == local.year &&
      now.month == local.month &&
      now.day == local.day;
  final time = DateFormat('HH:mm').format(local);
  final date = isToday ? 'сегодня' : DateFormat('dd.MM.yyyy').format(local);
  return '$fieldsCount полей · $date, $time';
}

String formatUploadedAt(DateTime dt) {
  final local = dt.isUtc ? dt.toLocal() : dt;
  return 'Загружено ${DateFormat('dd.MM.yyyy, HH:mm').format(local)}';
}
