import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

DateTime? parseBondStatusDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;

  final text = value.toString().trim();
  if (text.isEmpty) return null;
  final isoDate = DateTime.tryParse(text);
  if (isoDate != null) return isoDate;

  final parts = text.split(RegExp(r'[/.-]'));
  if (parts.length != 3) return null;
  final first = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final third = int.tryParse(parts[2]);
  if (first == null || month == null || third == null) return null;

  final yearFirst = first > 31;
  final year = yearFirst ? first : third;
  final day = yearFirst ? third : first;
  if (year < 100 || month < 1 || month > 12 || day < 1 || day > 31) {
    return null;
  }
  final parsed = DateTime(year, month, day);
  return parsed.year == year && parsed.month == month && parsed.day == day
      ? parsed
      : null;
}

DateTime _addMonthsClamped(DateTime date, int months) {
  final monthIndex = date.year * 12 + date.month - 1 + months;
  final year = monthIndex ~/ 12;
  final month = monthIndex % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, date.day > lastDay ? lastDay : date.day);
}

Color? bondNameCellColor({
  required dynamic bondDate,
  required dynamic expiryDate,
  DateTime? today,
}) {
  final start = parseBondStatusDate(bondDate);
  final expiry = parseBondStatusDate(expiryDate);
  if (expiry == null) return null;

  final now = today ?? DateTime.now();
  final currentDay = DateTime(now.year, now.month, now.day);
  final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
  if (!expiryDay.isAfter(currentDay)) return Colors.red.shade100;
  if (start == null) return null;

  final greenStart = _addMonthsClamped(start, 36);
  final yellowStart = _addMonthsClamped(start, 46);
  if (!currentDay.isBefore(yellowStart)) return Colors.yellow.shade100;
  if (!currentDay.isBefore(greenStart)) return Colors.green.shade100;
  return null;
}
