import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_provider.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart' as DateUtils;
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  final List<RequestModel> requests;
  final List<PaymentModel> payments;
  final List<TenantModel> tenants;
  final void Function(RequestModel) onSelectRequest;

  const HomeScreen({
    super.key,
    required this.requests,
    required this.payments,
    required this.tenants,
    required this.onSelectRequest,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final myRequests = user.isLandlord
        ? requests
        : requests.where((r) => r.tenantId == user.id).toList();
    final pending = requests.where((r) => r.status == 'pending').length;
    final overdue = requests.where((r) => r.isOverdue).length;
    final landlordPenalties = payments
        .where((p) => p.method.contains('Landlord Penalty') || p.tenantId == 0)
        .fold(0.0, (a, p) => a + p.amount);
    final lateRentPenalties = payments
        .where((p) => p.method == 'Late Rent Penalty')
        .fold(0.0, (a, p) => a + p.amount);
    final tenantLatePenalty = user.isLandlord
        ? 0.0
        : payments
            .where(
                (p) => p.tenantId == user.id && p.method == 'Late Rent Penalty')
            .fold(0.0, (a, p) => a + p.amount);
    final paidCount = payments
        .where((p) => p.status == 'confirmed' && p.method != 'Landlord Penalty')
        .length;
    final totalCollected = payments
        .where((p) =>
            p.status == 'confirmed' &&
            p.method != 'Landlord Penalty' &&
            p.method != 'Late Rent Penalty')
        .fold(0.0, (a, p) => a + p.amount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Hero ──────────────────────────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Good day 👋',
                style: GoogleFonts.dmSans(fontSize: 14, color: Colors.white60)),
            const SizedBox(height: 4),
            Text(user.name.split(' ').first,
                style: GoogleFonts.dmSerifDisplay(
                    fontSize: 30, color: Colors.white)),
            const SizedBox(height: 16),
            Row(
                children: user.isLandlord
                    ? [
                        _HeroStat('$pending', 'Pending Issues'),
                        if (overdue > 0) ...[
                          const SizedBox(width: 6),
                          _HeroStat('$overdue', 'Overdue ⚠️', isWarning: true),
                          const SizedBox(width: 6),
                        ] else
                          const SizedBox(width: 12),
                        _HeroStat('$paidCount/${tenants.length}', 'Rent Paid'),
                        const SizedBox(width: 12),
                        _HeroStat('${tenants.length}', 'Tenants'),
                      ]
                    : [
                        _HeroStat(
                            '${myRequests.where((r) => r.status == 'pending').length}',
                            'Open Issues'),
                        const SizedBox(width: 12),
                        _HeroStat(user.unit ?? '—', 'Your Unit'),
                      ]),
          ]),
        ),
        const SizedBox(height: 16),

        // ── Stats (landlord) ──────────────────────────────────────────────
        if (user.isLandlord) ...[
          Row(children: [
            Expanded(
                child: _StatCard(
                    '${requests.where((r) => r.status == 'resolved').length}',
                    'Resolved Requests')),
            const SizedBox(width: 10),
            Expanded(
                child: _StatCard('Ksh ${totalCollected.toStringAsFixed(0)}',
                    'Rent Collected')),
            if (landlordPenalties > 0) ...[
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  'Ksh ${landlordPenalties.toStringAsFixed(0)}',
                  'Landlord Penalties ⚠️',
                  isWarning: true,
                ),
              ),
            ],
            if (lateRentPenalties > 0) ...[
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  'Ksh ${lateRentPenalties.toStringAsFixed(0)}',
                  'Late Rent Penalties ⚠️',
                  isWarning: true,
                ),
              ),
            ],
          ]),
          const SizedBox(height: 16),
        ],

        // ── Recent Requests ───────────────────────────────────────────────
        SectionLabel(user.isLandlord ? 'Recent Requests' : 'My Requests'),
        if (myRequests.isEmpty)
          const EmptyState(emoji: '🔧', message: 'No requests yet'),
        for (final req in myRequests.take(3))
          _RequestCard(
              req: req,
              showTenant: user.isLandlord,
              onTap: () => onSelectRequest(req)),

        // ── Rent status (tenant) ──────────────────────────────────────────
        if (!user.isLandlord) ...[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Rent Status',
                              style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text('Ksh 8,000',
                              style: GoogleFonts.dmSans(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary)),
                          Text('Due: 5th of each month',
                              style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                        ]),
                    StatusBadge.fromStatus('confirmed'),
                  ]),
            ),
          ),
          if (tenantLatePenalty > 0) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber,
                        color: AppColors.danger, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Late Penalty Due',
                              style: GoogleFonts.dmSans(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.danger)),
                          Text(
                              'Ksh ${tenantLatePenalty.toStringAsFixed(0)} (pay immediately)',
                              style: GoogleFonts.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.danger)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
        const SizedBox(height: 80),
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value, label;
  final bool isWarning;
  const _HeroStat(this.value, this.label, {this.isWarning = false});

  @override
  Widget build(Context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.white12, borderRadius: BorderRadius.circular(12)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: GoogleFonts.dmSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isWarning ? Colors.orange[300]! : Colors.white)),
            const SizedBox(height: 2),
            Text(label,
                style: GoogleFonts.dmSans(fontSize: 11, color: Colors.white60)),
          ]),
        ),
      );
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final bool isWarning;
  const _StatCard(this.value, this.label, {this.isWarning = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 8)
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: GoogleFonts.dmSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color:
                      isWarning ? const Color(0xFFFF9800) : AppColors.primary)),
          Text(label,
              style: GoogleFonts.dmSans(
                  fontSize: 12, color: AppColors.textSecondary)),
        ]),
      );
}

class _RequestCard extends StatelessWidget {
  final RequestModel req;
  final bool showTenant;
  final VoidCallback onTap;
  const _RequestCard(
      {required this.req, required this.showTenant, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border(
                left: BorderSide(color: priorityColor(req.priority), width: 3)),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 8)
            ],
          ),
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(req.title,
                      style: GoogleFonts.dmSans(
                          fontSize: 15, fontWeight: FontWeight.w600))),
              StatusBadge.fromStatus(req.status),
            ]),
            const SizedBox(height: 4),
            Text(req.category,
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              if (showTenant && req.tenantName != null)
                Text('👤 ${req.tenantName}',
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppColors.textSecondary)),
              Text(req.createdAt.split('T').first,
                  style: GoogleFonts.dmSans(
                      fontSize: 11, color: AppColors.textSecondary)),
              StatusBadge.fromPriority(req.priority),
            ]),
          ]),
        ),
      );
}
