import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF8F7F4);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE6E3DC);
  static const ink = Color(0xFF1C1917);
  static const muted = Color(0xFF78716C);
  static const accent = Color(0xFF1F4E43);
  static const accentSoft = Color(0xFFEAF1EE);
  static const danger = Color(0xFFB43C2E);
}

Color categoryColor(String category) {
  switch (category) {
    case 'İş':
      return const Color(0xFF2C4A6E);
    case 'Sağlık':
      return const Color(0xFF9A4A3A);
    case 'Eğitim':
      return const Color(0xFF7C5826);
    case 'Kişisel':
    default:
      return const Color(0xFF1F4E43);
  }
}

const List<String> turkishMonths = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const List<String> turkishWeekdaysFull = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const List<String> turkishWeekdaysShort = [
  'Pzt',
  'Sal',
  'Çar',
  'Per',
  'Cum',
  'Cmt',
  'Paz',
];

String formatFullDate(DateTime date) {
  final month = turkishMonths[date.month - 1];
  final weekday = turkishWeekdaysFull[date.weekday - 1];
  return '${date.day} $month, $weekday';
}

String formatMonthYear(DateTime date) {
  return '${turkishMonths[date.month - 1]} ${date.year}';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}