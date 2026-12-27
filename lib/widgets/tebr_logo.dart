import 'package:flutter/material.dart';

class TebrLogo extends StatelessWidget {
  const TebrLogo({
    super.key,
    this.mark = false,
    this.width = 260,
    this.height = 110,
  });

  final bool mark;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Image.asset(
        mark ? 'images/tebr_mark.png' : 'images/tebr_logo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
  }
}
