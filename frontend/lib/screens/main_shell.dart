import 'dart:async';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_provider.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart' as AppDateUtils;
import '../services/mock_data.dart';
import 'home_screen.dart';
import 'request_detail_screen.dart';
import 'other_screens.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  List<RequestModel> _requests = [];
  List<PaymentModel> _payments = [];
  List<TenantModel> _tenants = [];
  List<NotificationModel> _notifications = [];
  int _unread = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    // Periodic check for new penalties every 30 min
    Timer.periodic(const Duration(minutes: 30), (timer) {
      if (mounted) _loadData();
    });
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    // Get user before async operation
    final user = context.read<AuthProvider>().user!;

    // Simulate network delay for demo
    await Future.delayed(const Duration(milliseconds: 500));

    // Use mock data instead of API calls
    List<RequestModel> requests = List.from(MockData.requests);
    List<PaymentModel> payments = List.from(MockData.payments);
    List<TenantModel> tenants =
        List.from(MockData.tenants); // always load for notifications
    List<NotificationModel> notifications = List.from(MockData.notifications);

    // Auto-charge logic for landlords
    if (user.isLandlord) {
      final now = DateTime.now();
      bool changed = false;

      for (final req in requests) {
        if (req.isOverdue && req.status == 'pending') {
          // ✅ Correct null-safe check
          final existingPenalty = payments.firstWhereOrNull(
              (p) => p.reference?.contains('PEN-REQ${req.id}') ?? false);

          if (existingPenalty == null) {
            final dueDate = req.dueDate!;
            final days = AppDateUtils.DateUtils.daysOverdue(dueDate);
            final multiplier =
                AppDateUtils.DateUtils.priorityMultiplier(req.priority);
            final penaltyAmount = 500 * days * multiplier;

            final penalty = PaymentModel(
              id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
              tenantId: 0, // landlord penalty
              tenantName: 'Penalty - ${req.title}',
              tenantUnit: 'Overdue Request #${req.id}',
              amount: penaltyAmount,
              month: '${now.month}/${now.year}',
              method: 'Landlord Penalty',
              reference: 'PEN-REQ${req.id}-${now.year}-${now.month}',
              status: 'pending',
              confirmedAt: null,
              createdAt: now.toIso8601String(),
            );

            payments.add(penalty);

            // Add notification
            notifications.add(NotificationModel(
              id: DateTime.now().millisecondsSinceEpoch,
              type: 'penalty',
              message:
                  'Penalty of Ksh ${penaltyAmount.toStringAsFixed(0)} charged for overdue request "${req.title}" (${days}d overdue)',
              read: false,
              createdAt: now.toIso8601String(),
            ));

            changed = true;
          }
        }
      }

      if (changed) {
        _unread = notifications.where((n) => !n.read).length;
      }

      // Tenant late rent penalties
      bool tenantChanged = false;
      final tenantNow = DateTime.now();
      for (final tenant in tenants) {
        if (tenantNow.day > 5 && !tenant.rentPaid) {
          final months = AppDateUtils.DateUtils.computeUnpaidMonths(
              payments, tenant.id, tenantNow);
          final existing = payments.firstWhereOrNull(
              (p) => p.reference?.contains('LATE-RENT-${tenant.id}') ?? false);
          if (existing == null && months > 0) {
            final amount =
                AppDateUtils.DateUtils.computeLateRentPenalty(months);
            final penalty = PaymentModel(
              id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
              tenantId: tenant.id,
              tenantName: 'Late Rent Penalty - ${tenant.name}',
              tenantUnit: tenant.unit ?? 'Unit',
              amount: amount,
              month: '${now.month}/${now.year}',
              method: 'Late Rent Penalty',
              reference: 'LATE-RENT-${tenant.id}-${now.month}-${now.year}',
              status: 'pending',
              confirmedAt: null,
              createdAt: now.toIso8601String(),
            );
            payments.add(penalty);

            notifications.add(NotificationModel(
              id: DateTime.now().millisecondsSinceEpoch,
              type: 'late_rent',
              message:
                  'Late rent penalty of Ksh ${amount.toStringAsFixed(0)} for ${tenant.name} (${months} months late)',
              read: false,
              createdAt: now.toIso8601String(),
            ));
            tenantChanged = true;
          }
        }
      }
      if (tenantChanged) {
        _unread = notifications.where((n) => !n.read).length;
      }
    }

    setState(() {
      _requests = requests;
      _payments = payments;
      _tenants = tenants;
      _notifications = notifications;
      _unread = notifications.where((n) => !n.read).length;
      _loading = false;
    });
  }

  void _openRequest(RequestModel req) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              RequestDetailScreen(req: req, onUpdated: () => setState(() {}))),
    );
  }

  void _openNewRequest() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => NewRequestSheet(
          onCreated: (req) => setState(() => _requests.insert(0, req))),
    );
  }

  Future<void> _openNotifications() async {
    // Mark all notifications as read (local mock)
    setState(() {
      for (final n in _notifications) {
        n.read = true;
      }
      _unread = 0;
    });
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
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
              Text('Notifications',
                  style: GoogleFonts.dmSerifDisplay(fontSize: 22)),
              const SizedBox(height: 12),
              if (_notifications.isEmpty)
                Center(
                    child: Text('No notifications',
                        style: GoogleFonts.dmSans(
                            color: AppColors.textSecondary))),
              for (final n in _notifications)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: n.read ? AppColors.border : AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(n.message,
                                  style: GoogleFonts.dmSans(fontSize: 14)),
                              Text(n.createdAt.split('T').first,
                                  style: GoogleFonts.dmSans(
                                      fontSize: 11,
                                      color: AppColors.textSecondary)),
                            ])),
                      ]),
                ),
            ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;

    final tabs = [
      HomeScreen(
          requests: _requests,
          payments: _payments,
          tenants: _tenants,
          onSelectRequest: _openRequest),
      RequestsScreen(
          requests: _requests,
          onSelectRequest: _openRequest,
          onNewRequest: _openNewRequest),
      PaymentsScreen(payments: _payments, tenants: _tenants),
      if (user.isLandlord)
        TenantsScreen(
          tenants: _tenants,
          requests: _requests,
          onAddTenant: (tenant) => setState(() => _tenants.add(tenant)),
          onDeleteTenant: (id) =>
              setState(() => _tenants.removeWhere((t) => t.id == id)),
        ),
      const ProfileScreen(),
    ];

    final navItems = [
      const BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.build_outlined),
          activeIcon: Icon(Icons.build),
          label: 'Requests'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.payments_outlined),
          activeIcon: Icon(Icons.payments),
          label: 'Payments'),
      if (user.isLandlord)
        const BottomNavigationBarItem(
            icon: Icon(Icons.apartment_outlined),
            activeIcon: Icon(Icons.apartment),
            label: 'Tenants'),
      const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('HousingHub',
            style:
                GoogleFonts.dmSerifDisplay(fontSize: 22, color: Colors.white)),
        backgroundColor: AppColors.primary,
        actions: [
          Stack(children: [
            IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: Colors.white),
                onPressed: _openNotifications),
            if (_unread > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: AppColors.accent, shape: BoxShape.circle),
                ),
              ),
          ]),
          GestureDetector(
            onTap: () => setState(() => _currentIndex = tabs.length - 1),
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(10)),
              child: Center(
                  child: Text(user.initials,
                      style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary))),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(onRefresh: _loadData, child: tabs[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: navItems,
      ),
    );
  }
}
