import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_provider.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';

// ── Payments Screen ───────────────────────────────────────────────────────────
class PaymentsScreen extends StatelessWidget {
  final List<PaymentModel> payments;
  final List<TenantModel> tenants;

  const PaymentsScreen(
      {super.key, required this.payments, required this.tenants});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final confirmed = payments.where((p) => p.status == 'confirmed');
    final totalPaid = confirmed.fold(0.0, (a, p) => a + p.amount);
    final totalExpect = tenants.fold(0.0, (a, t) => a + t.rentDue);
    final paidCount = confirmed.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (user.isLandlord) ...[
          Card(
              child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('This Month\'s Collection',
                  style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.5)),
              const SizedBox(height: 8),
              Text('Ksh ${totalPaid.toStringAsFixed(0)}',
                  style: GoogleFonts.dmSans(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              Text('of Ksh ${totalExpect.toStringAsFixed(0)} expected',
                  style: GoogleFonts.dmSans(
                      fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: totalExpect > 0 ? totalPaid / totalExpect : 0,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text('$paidCount of ${tenants.length} tenants paid',
                  style: GoogleFonts.dmSans(
                      fontSize: 12, color: AppColors.textSecondary)),
            ]),
          )),
          const SizedBox(height: 16),
        ],
        if (payments.any((p) =>
            p.method.contains('Landlord Penalty') || p.tenantId == 0)) ...[
          SectionLabel('Landlord Penalty Charges'),
          ...payments
              .where((p) =>
                  p.method.contains('Landlord Penalty') || p.tenantId == 0)
              .map((p) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(Icons.warning_amber,
                          color: AppColors.danger, size: 28),
                      title: Text(p.tenantName ?? 'Landlord Penalty',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w600,
                              color: AppColors.danger)),
                      subtitle: Text(
                          '${p.tenantUnit ?? ''} · ${p.reference ?? ''}',
                          style: GoogleFonts.dmSans(fontSize: 12)),
                      trailing: Text('Ksh ${p.amount.toStringAsFixed(0)}',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger)),
                    ),
                  )),
          const SizedBox(height: 16),
        ],
        if (payments.any((p) => p.method == 'Late Rent Penalty')) ...[
          SectionLabel('Late Rent Penalty Charges'),
          ...payments
              .where((p) => p.method == 'Late Rent Penalty')
              .map((p) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(Icons.warning_amber,
                          color: AppColors.danger, size: 28),
                      title: Text(p.tenantName ?? 'Late Rent Penalty',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w600,
                              color: AppColors.danger)),
                      subtitle: Text(
                          '${p.tenantUnit ?? ''} · ${p.reference ?? ''}',
                          style: GoogleFonts.dmSans(fontSize: 12)),
                      trailing: Text('Ksh ${p.amount.toStringAsFixed(0)}',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger)),
                    ),
                  )),
          const SizedBox(height: 16),
        ],
        SectionLabel('Tenant Payments'),
        Card(
            child: Column(
                children: tenants.map((tenant) {
          final payment =
              payments.where((p) => p.tenantId == tenant.id).firstOrNull;
          return ListTile(
            leading: AvatarWidget(initials: tenant.initials),
            title: Text(tenant.name,
                style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
            subtitle: Text(
                '${tenant.unit ?? ''} · ${payment?.method ?? 'Not paid'}${payment?.reference != null ? ' · ${payment!.reference}' : ''}',
                style: GoogleFonts.dmSans(fontSize: 12)),
            trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Ksh ${tenant.rentDue.toStringAsFixed(0)}',
                      style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                  const SizedBox(height: 3),
                  StatusBadge(
                    label: tenant.rentPaid ? '✓ Paid' : '⚠ Unpaid',
                    bg: tenant.rentPaid
                        ? AppColors.successLight
                        : AppColors.dangerLight,
                    fg: tenant.rentPaid ? AppColors.success : AppColors.danger,
                  ),
                ]),
          );
        }).toList())),
        if (!user.isLandlord) ...[
          const SizedBox(height: 16),
          SectionLabel('Payment History'),
          Card(
              child: Column(children: [
            for (final p in [
              {
                'month': 'February 2026',
                'ref': 'QD73KL9',
                'date': 'Feb 3',
                'amount': 8000
              },
              {
                'month': 'January 2026',
                'ref': 'QC12AB3',
                'date': 'Jan 3',
                'amount': 8000
              },
              {
                'month': 'December 2025',
                'ref': 'QB98CD7',
                'date': 'Dec 4',
                'amount': 8000
              },
            ])
              ListTile(
                title: Text(p['month'] as String,
                    style: GoogleFonts.dmSans(fontWeight: FontWeight.w600)),
                subtitle: Text('M-Pesa · ${p['ref']} · ${p['date']}',
                    style: GoogleFonts.dmSans(fontSize: 12)),
                trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Ksh ${p['amount']}',
                          style: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                      Text('Confirmed',
                          style: GoogleFonts.dmSans(
                              fontSize: 12, color: AppColors.success)),
                    ]),
              ),
          ])),
        ],
        const SizedBox(height: 80),
      ],
    );
  }
}

// ── Add Tenant Sheet ─────────────────────────────────────────────────────────
class AddTenantSheet extends StatefulWidget {
  final void Function(TenantModel) onAdd;

  const AddTenantSheet({super.key, required this.onAdd});

  @override
  State<AddTenantSheet> createState() => _AddTenantSheetState();
}

class _AddTenantSheetState extends State<AddTenantSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _unitController = TextEditingController();
  final _rentController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _unitController.dispose();
    _rentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final tenant = TenantModel(
        id: DateTime.now().millisecondsSinceEpoch,
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        unit: _unitController.text.trim(),
        rentDue: double.tryParse(_rentController.text.trim()) ?? 0,
        rentPaid: false,
      );
      widget.onAdd(tenant);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Form(
          key: _formKey,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('Add New Tenant',
                    style: GoogleFonts.dmSerifDisplay(fontSize: 22)),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: _inputDecoration('Full Name'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: _inputDecoration('Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: _inputDecoration('Phone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _unitController,
                  decoration: _inputDecoration('Unit/Apartment'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rentController,
                  decoration: _inputDecoration('Monthly Rent (Ksh)'),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Add Tenant', onPressed: _submit),
              ]),
        ),
      );

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );
}

// ── Tenants Screen ────────────────────────────────────────────────────────────
class TenantsScreen extends StatelessWidget {
  final List<TenantModel> tenants;
  final List<RequestModel> requests;
  final void Function(TenantModel) onAddTenant;
  final void Function(int) onDeleteTenant;

  const TenantsScreen({
    super.key,
    required this.tenants,
    required this.requests,
    required this.onAddTenant,
    required this.onDeleteTenant,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        body: tenants.isEmpty
            ? const EmptyState(emoji: '👥', message: 'No tenants yet')
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tenants.length,
                itemBuilder: (_, i) {
                  final tenant = tenants[i];
                  final openCount = requests
                      .where((r) =>
                          r.tenantId == tenant.id && r.status != 'resolved')
                      .length;
                  return GestureDetector(
                    onTap: () => _showTenantDetail(context, tenant),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withAlpha(13), blurRadius: 8)
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                        Row(children: [
                          AvatarWidget(initials: tenant.initials),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(tenant.name,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                                Text(
                                    '${tenant.unit ?? ''} · ${tenant.phone ?? ''}',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        color: AppColors.textSecondary)),
                              ])),
                        ]),
                        const SizedBox(height: 12),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Monthly Rent',
                                        style: GoogleFonts.dmSans(
                                            fontSize: 12,
                                            color: AppColors.textSecondary)),
                                    Text(
                                        'Ksh ${tenant.rentDue.toStringAsFixed(0)}',
                                        style: GoogleFonts.dmSans(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary)),
                                  ]),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    StatusBadge(
                                      label: tenant.rentPaid
                                          ? '✓ Paid'
                                          : '⚠ Unpaid',
                                      bg: tenant.rentPaid
                                          ? AppColors.successLight
                                          : AppColors.dangerLight,
                                      fg: tenant.rentPaid
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                                    if (openCount > 0) ...[
                                      const SizedBox(height: 4),
                                      StatusBadge.fromStatus('pending'),
                                    ]
                                  ]),
                            ]),
                      ]),
                    ),
                  );
                },
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddTenantSheet(context),
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      );

  void _showAddTenantSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => AddTenantSheet(onAdd: onAddTenant),
    );
  }

  void _showTenantDetail(BuildContext context, TenantModel tenant) {
    final open = requests
        .where((r) => r.tenantId == tenant.id && r.status != 'resolved')
        .toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Row(children: [
                AvatarWidget(initials: tenant.initials, size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tenant.name,
                            style: GoogleFonts.dmSans(
                                fontSize: 20, fontWeight: FontWeight.w700)),
                        Text(tenant.unit ?? '',
                            style: GoogleFonts.dmSans(
                                fontSize: 14, color: AppColors.textSecondary)),
                      ]),
                ),
              ]),
              const SizedBox(height: 20),
              InfoRow(label: 'Phone', value: tenant.phone ?? '—'),
              InfoRow(label: 'Email', value: tenant.email),
              InfoRow(
                  label: 'Monthly Rent',
                  value: 'Ksh ${tenant.rentDue.toStringAsFixed(0)}'),
              Row(children: [
                StatusBadge(
                  label: tenant.rentPaid
                      ? '✓ Paid for this month'
                      : '⚠ Rent Not Paid',
                  bg: tenant.rentPaid
                      ? AppColors.successLight
                      : AppColors.dangerLight,
                  fg: tenant.rentPaid ? AppColors.success : AppColors.danger,
                ),
              ]),
              if (open.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Open Requests',
                    style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                for (final r in open)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border(
                            left: BorderSide(
                                color: priorityColor(r.priority), width: 3))),
                    child: Row(children: [
                      Expanded(
                          child: Text(r.title,
                              style: GoogleFonts.dmSans(
                                  fontSize: 13, fontWeight: FontWeight.w500))),
                      StatusBadge.fromStatus(r.status),
                    ]),
                  ),
              ],
              const SizedBox(height: 20),
              // Delete button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _confirmDelete(context, tenant);
                  },
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove Tenant'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerLight,
                    foregroundColor: AppColors.danger,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TenantModel tenant) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove Tenant?',
            style: GoogleFonts.dmSans(fontWeight: FontWeight.w700)),
        content: Text(
            'Are you sure you want to remove ${tenant.name} from your tenants? This action cannot be undone.',
            style: GoogleFonts.dmSans()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDeleteTenant(tenant.id);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

// ── Profile Screen ────────────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Coming Soon',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This feature is not yet available.',
          style: GoogleFonts.dmSans(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight]),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Row(children: [
            AvatarWidget(
                initials: user.initials,
                size: 64,
                bg: AppColors.accent,
                fg: AppColors.primary),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.name,
                  style: GoogleFonts.dmSerifDisplay(
                      fontSize: 22, color: Colors.white)),
              Text(user.isLandlord ? 'Property Owner' : 'Tenant',
                  style:
                      GoogleFonts.dmSans(fontSize: 13, color: Colors.white60)),
              if (user.unit != null)
                Text(user.unit!,
                    style: GoogleFonts.dmSans(
                        fontSize: 14, color: Colors.white70)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),

        Card(
            child: Column(children: [
          for (final item in [
            (
              Icons.person_outline,
              'Edit Profile',
              () => _showComingSoon(context)
            ),
            (
              Icons.notifications_outlined,
              'Notifications',
              () => _showComingSoon(context)
            ),
            (
              Icons.home_outlined,
              user.isLandlord ? 'My Properties' : 'My Unit',
              () => _showComingSoon(context)
            ),
            (
              Icons.phone_android,
              'M-Pesa Settings',
              () => _showComingSoon(context)
            ),
            (
              Icons.help_outline,
              'Help & Support',
              () => _showComingSoon(context)
            ),
          ])
            ListTile(
              onTap: item.$3,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(item.$1, color: AppColors.primary, size: 20),
              ),
              title: Text(item.$2,
                  style: GoogleFonts.dmSans(
                      fontSize: 15, fontWeight: FontWeight.w500)),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 14, color: AppColors.textSecondary),
            ),
        ])),

        const SizedBox(height: 8),
        Card(
            child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ABOUT',
                style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5)),
            const SizedBox(height: 8),
            Text(
                'HousingHub — Centralized tenant & landlord communication. Built by Tech Homes · University of Embu (SIT 326).',
                style: GoogleFonts.dmSans(
                    fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
          ]),
        )),

        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: () => context.read<AuthProvider>().logout(),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text('Sign Out'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.dangerLight,
            foregroundColor: AppColors.danger,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}
