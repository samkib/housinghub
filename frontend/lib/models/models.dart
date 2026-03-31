// ── User Model ────────────────────────────────────────────────────────────────
class UserModel {
  final int id;
  final String name;
  final String email;
  final String role; // 'landlord' | 'tenant'
  final String? phone;
  final String? unit;
  final int? landlordId;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.unit,
    this.landlordId,
  });

  String get initials => name.split(' ').map((w) => w[0]).take(2).join();
  bool get isLandlord => role == 'landlord';

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'],
        name: j['name'],
        email: j['email'],
        role: j['role'],
        phone: j['phone'],
        unit: j['unit'],
        landlordId: j['landlord_id'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
        'unit': unit,
        'landlord_id': landlordId,
      };
}

// ── Maintenance Request Model ─────────────────────────────────────────────────
class RequestModel {
  final int id;
  final String title;
  final String description;
  final String category;
  final String priority;
  String status;
  final int tenantId;
  final String? tenantName;
  final String? tenantUnit;
  String? response;
  String? respondedAt;
  final String createdAt;
  DateTime? dueDate;

  RequestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.tenantId,
    this.tenantName,
    this.tenantUnit,
    this.response,
    this.respondedAt,
    required this.createdAt,
    this.dueDate,
  }) {
    if (dueDate == null) {
      dueDate = DateTime.parse(createdAt).add(const Duration(hours: 48));
    }
  }

  bool get isOverdue =>
      dueDate != null &&
      DateTime.now().isAfter(dueDate!) &&
      status == 'pending';

  factory RequestModel.fromJson(Map<String, dynamic> j) => RequestModel(
        id: j['id'],
        title: j['title'],
        description: j['description'],
        category: j['category'],
        priority: j['priority'],
        status: j['status'],
        tenantId: j['tenant_id'],
        tenantName: j['tenant_name'],
        tenantUnit: j['tenant_unit'],
        response: j['response'],
        respondedAt: j['responded_at'],
        createdAt: j['created_at'],
        dueDate: j['due_date'] != null ? DateTime.parse(j['due_date']) : null,
      );

  Map<String, dynamic> toJson() => {
        ...{
          'id': id,
          'title': title,
          'description': description,
          'category': category,
          'priority': priority,
          'status': status,
          'tenant_id': tenantId,
          'tenant_name': tenantName,
          'tenant_unit': tenantUnit,
          'response': response,
          'responded_at': respondedAt,
          'created_at': createdAt,
        },
        if (dueDate != null) 'due_date': dueDate!.toIso8601String(),
      };
}

// ── Payment Model ─────────────────────────────────────────────────────────────
class PaymentModel {
  final int id;
  final int tenantId;
  final String? tenantName;
  final String? tenantUnit;
  final double amount;
  final String month;
  final String method;
  final String? reference;
  String status;
  final String? confirmedAt;
  final String createdAt;

  PaymentModel({
    required this.id,
    required this.tenantId,
    this.tenantName,
    this.tenantUnit,
    required this.amount,
    required this.month,
    required this.method,
    this.reference,
    required this.status,
    this.confirmedAt,
    required this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> j) => PaymentModel(
        id: j['id'],
        tenantId: j['tenant_id'],
        tenantName: j['tenant_name'],
        tenantUnit: j['tenant_unit'],
        amount: (j['amount'] as num).toDouble(),
        month: j['month'],
        method: j['method'],
        reference: j['reference'],
        status: j['status'],
        confirmedAt: j['confirmed_at'],
        createdAt: j['created_at'],
      );
}

// ── Notification Model ────────────────────────────────────────────────────────
class NotificationModel {
  final int id;
  final String type;
  final String message;
  bool read;
  final String createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) =>
      NotificationModel(
        id: j['id'],
        type: j['type'],
        message: j['message'],
        read: j['read'],
        createdAt: j['created_at'],
      );
}

// ── Tenant Summary (landlord view) ────────────────────────────────────────────
class TenantModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? unit;
  final double rentDue;
  final bool rentPaid;

  TenantModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.unit,
    required this.rentDue,
    required this.rentPaid,
  });

  String get initials => name.split(' ').map((w) => w[0]).take(2).join();

  factory TenantModel.fromJson(Map<String, dynamic> j) => TenantModel(
        id: j['id'],
        name: j['name'],
        email: j['email'],
        phone: j['phone'],
        unit: j['unit'],
        rentDue: (j['rent_due'] as num).toDouble(),
        rentPaid: j['rent_paid'],
      );
}
