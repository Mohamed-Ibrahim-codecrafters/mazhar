import 'dart:async';
import 'package:flutter/material.dart';
import 'brand.dart';

class BrandClock extends StatefulWidget {
  const BrandClock({super.key, this.compact = false});
  final bool compact;

  @override
  State<BrandClock> createState() => _BrandClockState();
}

class _BrandClockState extends State<BrandClock> {
  DateTime now = DateTime.now();
  Timer? timer;
  static const weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = DateTime.now();
      if (next.year != now.year ||
          next.month != now.month ||
          next.day != now.day ||
          next.hour != now.hour ||
          next.minute != now.minute) {
        if (mounted) setState(() => now = next);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final morning = now.hour >= 5 && now.hour < 12;
    final greeting = morning ? 'صباح الخير' : 'مساء الخير';
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final time =
        '$hour:${now.minute.toString().padLeft(2, '0')} ${now.hour < 12 ? 'ص' : 'م'}';
    final date =
        '${weekdays[now.weekday - 1]}، ${now.day} ${months[now.month - 1]} ${now.year}';
    final foreground = widget.compact ? BrandColors.gold : BrandColors.ink;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: widget.compact ? 4 : 10,
        ),
        decoration:
            widget.compact
                ? null
                : BoxDecoration(
                  color: BrandColors.tealSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BrandColors.outline),
                ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    color: widget.compact ? BrandColors.gold : BrandColors.deepTeal,
                    fontWeight: FontWeight.bold,
                    fontSize: widget.compact ? 16 : 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('|', style: TextStyle(color: BrandColors.gold)),
                const SizedBox(width: 8),
                Text(
                  time,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    color: foreground,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text(
              date,
              style: TextStyle(
                fontFamily: 'Amiri',
                color: foreground,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
