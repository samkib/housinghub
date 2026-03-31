import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_provider.dart';
import '../models/models.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';

// ── Requests List Screen ──────────────────────────────────────────────────────
class RequestsScreen extends StatefulWidget {
  final List<RequestModel> requests;
  final void Function(RequestModel) onSelectRequest;
  final VoidCallback onNewRequest;

  const RequestsScreen({
    super.key,
    required this.requests,
    required this.onSelectRequest,
    required this.onNewRequest,
  });

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final myReqs = user.isLandlord
        ? widget.requests
        : widget.requests.where((r) => r.tenantId == user.id).toList();
    final filtered = _filter == 'all'
        ? myReqs
        : myReqs.where((r) => r.status == _filter).toList();

    return Stack(children: [
      Column(children: [
        // Filter chips
        Container(
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final f in [
                'all',
                'pending',
                'in-progress',
                'resolved'
              ]) ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: _filter == f
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: _filter == f
                                ? AppColors.primary
                                : AppColors.border,
                            width: 1.5),
                      ),
                      child: Text(
                        f == 'in-progress'
                            ? 'In Progress'
                            : f[0].toUpperCase() + f.substring(1),
                        style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _filter == f
                                ? Colors.white
                                : AppColors.textSecondary),
                      ),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
        // List
        Expanded(
            child: filtered.isEmpty
                ? const EmptyState(emoji: '🔧', message: 'No requests found')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final req = filtered[i];
                      return GestureDetector(
                        onTap: () => widget.onSelectRequest(req),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border(
                                left: BorderSide(
                                    color: priorityColor(req.priority),
                                    width: 3)),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withAlpha(13),
                                  blurRadius: 8)
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Expanded(
                                      child: Text(req.title,
                                          style: GoogleFonts.dmSans(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600))),
                                  StatusBadge.fromStatus(req.status),
                                ]),
                                const SizedBox(height: 4),
                                Text(
                                    req.description.length > 70
                                        ? '${req.description.substring(0, 70)}…'
                                        : req.description,
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        color: AppColors.textSecondary)),
                                const SizedBox(height: 8),
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (!user.isLandlord &&
                                          req.tenantName != null)
                                        Text('👤 ${req.tenantName}',
                                            style: GoogleFonts.dmSans(
                                                fontSize: 12,
                                                color: AppColors.textSecondary))
                                      else
                                        const SizedBox(),
                                      Text(req.createdAt.split('T').first,
                                          style: GoogleFonts.dmSans(
                                              fontSize: 11,
                                              color: AppColors.textSecondary)),
                                      StatusBadge.fromPriority(req.priority),
                                    ]),
                              ]),
                        ),
                      );
                    },
                  )),
      ]),

      // FAB (tenant only)
      if (!context.watch<AuthProvider>().user!.isLandlord)
        Positioned(
          bottom: 88,
          right: 20,
          child: FloatingActionButton(
            onPressed: widget.onNewRequest,
            backgroundColor: AppColors.accent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.add, color: AppColors.primary),
          ),
        ),
    ]);
  }
}

// ── Request Detail Screen ─────────────────────────────────────────────────────
class RequestDetailScreen extends StatefulWidget {
  final RequestModel req;
  final VoidCallback onUpdated;
  const RequestDetailScreen(
      {super.key, required this.req, required this.onUpdated});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  final _responseCtrl = TextEditingController();
  bool _responding = false;
  bool _resolving = false;

  @override
  void dispose() {
    _responseCtrl.dispose();
    super.dispose();
  }

  Future<void> _respond() async {
    if (_responseCtrl.text.trim().isEmpty) return;

    // Capture values before async
    final responseText = _responseCtrl.text.trim();

    setState(() => _responding = true);

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock response - update local data
    widget.req.response = responseText;
    widget.req.status = 'in-progress';
    widget.req.respondedAt = DateTime.now().toIso8601String();
    _responseCtrl.clear();
    widget.onUpdated();

    if (mounted) {
      setState(() {});
      _showSnack('Response sent!');
      setState(() => _responding = false);
    }
  }

  Future<void> _resolve() async {
    setState(() => _resolving = true);

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock resolve - update local data
    widget.req.status = 'resolved';
    widget.onUpdated();

    if (mounted) {
      setState(() {});
      Navigator.pop(context);
      _showSnack('Marked as resolved!');
      setState(() => _resolving = false);
    }
  }

  void _showSnack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppColors.danger : AppColors.primary,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user!;
    final req = widget.req;

    return Scaffold(
      appBar: AppBar(title: const Text('Request Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Title & badges
          Text(req.title, style: GoogleFonts.dmSerifDisplay(fontSize: 22)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            StatusBadge.fromStatus(req.status),
            StatusBadge.fromPriority(req.priority),
          ]),
          const SizedBox(height: 20),

          Card(
              child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              InfoRow(
                  label: 'Filed by',
                  value:
                      '${req.tenantName ?? 'Tenant'} · ${req.tenantUnit ?? ''}'),
              InfoRow(label: 'Category', value: req.category),
              InfoRow(
                  label: 'Date filed', value: req.createdAt.split('T').first),
              if (req.dueDate != null)
                InfoRow(
                    label: 'Due date',
                    value: req.dueDate!.toLocal().toString().split(' ')[0]),
              if (req.isOverdue)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: StatusBadge(
                      label: 'OVERDUE ⚠️',
                      bg: AppColors.dangerLight,
                      fg: AppColors.danger),
                ),
              InfoRow(label: 'Description', value: req.description),
            ]),
          )),
          const SizedBox(height: 12),

          // Response box
          req.response != null
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('✓ LANDLORD RESPONSE',
                            style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                                letterSpacing: 0.5)),
                        const SizedBox(height: 6),
                        Text(req.response!,
                            style: GoogleFonts.dmSans(fontSize: 14)),
                        if (req.respondedAt != null)
                          Text(req.respondedAt!.split('T').first,
                              style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  color: AppColors.textSecondary)),
                      ]),
                )
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('⏳ AWAITING RESPONSE',
                            style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF92400E),
                                letterSpacing: 0.5)),
                        const SizedBox(height: 4),
                        Text('Expected within 24 hours.',
                            style: GoogleFonts.dmSans(
                                fontSize: 13, color: const Color(0xFF78350F))),
                      ]),
                ),

          // Landlord actions
          if (user.isLandlord && req.status != 'resolved') ...[
            const SizedBox(height: 20),
            Text('Send a Response',
                style: GoogleFonts.dmSans(
                    fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _responseCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                  hintText: 'Describe the action you are taking…'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: PrimaryButton(
                      label: 'Send Response',
                      onPressed: _respond,
                      loading: _responding,
                      icon: Icons.send)),
              const SizedBox(width: 10),
              Expanded(
                  child: PrimaryButton(
                label: 'Resolve',
                onPressed: _resolve,
                loading: _resolving,
                color: AppColors.success,
                icon: Icons.check_circle_outline,
              )),
            ]),
          ],
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

// ── New Request Bottom Sheet ──────────────────────────────────────────────────
class NewRequestSheet extends StatefulWidget {
  final void Function(RequestModel) onCreated;
  const NewRequestSheet({super.key, required this.onCreated});

  @override
  State<NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<NewRequestSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = 'plumbing';
  String _priority = 'medium';
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.isEmpty || _descCtrl.text.isEmpty) return;
    setState(() => _loading = true);

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Get current user
    final user = context.read<AuthProvider>().user!;

    // Create mock request
    final newReq = RequestModel(
      id: DateTime.now().millisecondsSinceEpoch,
      tenantId: user.id,
      tenantName: user.name,
      tenantUnit: user.unit,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category[0].toUpperCase() + _category.substring(1),
      priority: _priority,
      status: 'pending',
      response: null,
      respondedAt: null,
      createdAt: DateTime.now().toIso8601String(),
    );

    widget.onCreated(newReq);
    if (mounted) {
      Navigator.pop(context);
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('New Request',
                    style: GoogleFonts.dmSerifDisplay(fontSize: 22)),
                Text('Submit a maintenance complaint',
                    style: GoogleFonts.dmSans(
                        fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    'plumbing',
                    'electrical',
                    'structural',
                    'internet',
                    'cleaning',
                    'security',
                    'other'
                  ]
                      .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c[0].toUpperCase() + c.substring(1))))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 14),
                Text('Priority',
                    style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                    spacing: 8,
                    children: ['urgent', 'high', 'medium', 'low']
                        .map((p) => GestureDetector(
                              onTap: () => setState(() => _priority = p),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: _priority == p
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: _priority == p
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: 1.5),
                                ),
                                child: Text(p[0].toUpperCase() + p.substring(1),
                                    style: GoogleFonts.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: _priority == p
                                            ? Colors.white
                                            : AppColors.textSecondary)),
                              ),
                            ))
                        .toList()),
                const SizedBox(height: 14),
                TextField(
                    controller: _descCtrl,
                    maxLines: 4,
                    decoration:
                        const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 20),
                PrimaryButton(
                    label: 'Submit Request',
                    onPressed: _submit,
                    loading: _loading,
                    color: AppColors.accent,
                    textColor: AppColors.primary,
                    icon: Icons.send),
              ]),
        ),
      );
}
