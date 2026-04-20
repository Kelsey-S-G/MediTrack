import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color bgColor;
  final Color textColor;

  const StatChip({super.key, required this.label, required this.value, required this.bgColor, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(value, style: GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
          Text(label, style: GoogleFonts.inter(fontSize: 10, color: textColor.withAlpha(179), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
