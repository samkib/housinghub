import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/constants.dart';

// ── Status Badge ──────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const StatusBadge({super.key, required this.label, required this.bg, required this.fg});

  factory StatusBadge.fromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':     return StatusBadge(label: 'Pending',     bg: const Color(0xFFFEF9C3), fg: const Color(0xFF854D0E));
      case 'in-progress': return StatusBadge(label: 'In Progress', bg: AppColors.infoLight,    fg: AppColors.info);
      case 'resolved':    return StatusBadge(label: 'Resolved',    bg: AppColors.successLight,  fg: AppColors.success);
      case 'confirmed':   return StatusBadge(label: 'Confirmed',   bg: AppColors.successLight,  fg: AppColors.success);
      case 'disputed':    return StatusBadge(label: 'Disputed',    bg: AppColors.dangerLight,   fg: AppColors.danger);
      default:            return StatusBadge(label: status,         bg: AppColors.border,        fg: AppColors.textSecondary);
    }
  }

  factory StatusBadge.fromPriority(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent': return StatusBadge(label: 'Urgent', bg: AppColors.dangerLight,      fg: AppColors.danger);
      case 'high':   return StatusBadge(label: 'High',   bg: const Color(0xFFFEE2E2),    fg: const Color(0xFF991B1B));
      case 'medium': return StatusBadge(label: 'Medium', bg: const Color(0xFFFEF3C7),    fg: const Color(0xFF92400E));
      default:       return StatusBadge(label: 'Low',    bg: AppColors.successLight,      fg: AppColors.success);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
  );
}

// ── Avatar Circle ─────────────────────────────────────────────────────────────
class AvatarWidget extends StatelessWidget {
  final String initials;
  final double size;
  final Color bg;
  final Color fg;
  const AvatarWidget({super.key, required this.initials, this.size = 46, this.bg = AppColors.primary, this.fg = Colors.white});

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.27)),
    child: Center(
      child: Text(initials, style: GoogleFonts.dmSans(fontSize: size * 0.35, fontWeight: FontWeight.w700, color: fg)),
    ),
  );
}

// ── Section Label ─────────────────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
  );
}

// ── Priority Border Left Card ─────────────────────────────────────────────────
Color priorityColor(String p) {
  switch (p) { case 'urgent': return AppColors.danger; case 'high': return const Color(0xFFE74C3C); case 'medium': return AppColors.accent; default: return AppColors.success; }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String emoji;
  final String message;
  const EmptyState({super.key, required this.emoji, required this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text(message, style: GoogleFonts.dmSans(fontSize: 15, color: AppColors.textSecondary), textAlign: TextAlign.center),
      ]),
    ),
  );
}

// ── Full-width Primary Button ─────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color? color;
  final Color? textColor;
  final IconData? icon;

  const PrimaryButton({
    super.key, required this.label, this.onPressed,
    this.loading = false, this.color, this.textColor, this.icon,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppColors.primary,
        foregroundColor: textColor ?? Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      child: loading
        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
        : Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
            Text(label, style: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600, color: textColor ?? Colors.white)),
          ]),
    ),
  );
}

// ── Info Row ──────────────────────────────────────────────────────────────────
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary, letterSpacing: 0.5)),
      const SizedBox(height: 3),
      Text(value, style: GoogleFonts.dmSans(fontSize: 15, color: AppColors.textPrimary)),
    ]),
  );
}
