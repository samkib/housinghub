import '../models/models.dart';

/// Mock data for offline/demo functionality
/// This allows the frontend to work without a backend server

class MockData {
  // Sample users for demo
  static final List<UserModel> users = [
    UserModel(
      id: 1,
      email: 'john@landlord.com',
      name: 'John Smith',
      role: 'landlord',
      phone: '+254712345678',
      unit: null,
      landlordId: null,
    ),
    UserModel(
      id: 2,
      email: 'jane@tenant.com',
      name: 'Jane Doe',
      role: 'tenant',
      phone: '+254798765432',
      unit: 'A101',
      landlordId: 1,
    ),
    UserModel(
      id: 3,
      email: 'bob@tenant.com',
      name: 'Bob Wilson',
      role: 'tenant',
      phone: '+254734567890',
      unit: 'B202',
      landlordId: 1,
    ),
    UserModel(
      id: 4,
      email: 'alice@tenant.com',
      name: 'Alice Johnson',
      role: 'tenant',
      phone: '+254711223344',
      unit: 'C303',
      landlordId: 1,
    ),
  ];

  // Sample requests
  static final List<RequestModel> requests = [
    RequestModel(
      id: 1,
      title: 'Leaking faucet in kitchen',
      description:
          'The kitchen faucet has been leaking for 2 days. Water is dripping constantly.',
      category: 'Plumbing',
      priority: 'high',
      status: 'pending',
      tenantId: 2,
      tenantName: 'Jane Doe',
      tenantUnit: 'A101',
      response: null,
      respondedAt: null,
      createdAt: '2024-10-01T10:30:00Z',
      dueDate: DateTime(2024, 10, 3, 10, 30), // overdue for demo
    ),
    RequestModel(
      id: 2,
      title: 'Broken AC unit',
      description:
          'The air conditioning unit is not working properly. It blows warm air.',
      category: 'Electrical',
      priority: 'high',
      status: 'pending',
      tenantId: 3,
      tenantName: 'Bob Wilson',
      tenantUnit: 'B202',
      response: null,
      respondedAt: null,
      createdAt: '2026-03-14T08:15:00Z',
    ),
    RequestModel(
      id: 3,
      title: 'Door lock not working',
      description: 'The main door lock is stuck and difficult to open.',
      category: 'Security',
      priority: 'medium',
      status: 'resolved',
      tenantId: 2,
      tenantName: 'Jane Doe',
      tenantUnit: 'A101',
      response: 'Lock has been replaced with a new one.',
      respondedAt: '2026-03-12T09:00:00Z',
      createdAt: '2026-03-10T14:00:00Z',
    ),
    RequestModel(
      id: 4,
      title: 'Paint touch-up needed',
      description: 'Wall paint is peeling near the window in the bedroom.',
      category: 'Maintenance',
      priority: 'low',
      status: 'resolved',
      tenantId: 3,
      tenantName: 'Bob Wilson',
      tenantUnit: 'B202',
      response: 'Wall has been repainted.',
      respondedAt: '2026-03-08T16:00:00Z',
      createdAt: '2026-03-05T11:00:00Z',
    ),
  ];

  // Sample payments
  static final List<PaymentModel> payments = [
    PaymentModel(
      id: 1,
      tenantId: 2,
      tenantName: 'Jane Doe',
      tenantUnit: 'A101',
      amount: 8000,
      month: 'March 2026',
      method: 'M-Pesa',
      reference: 'MPE123456',
      status: 'confirmed',
      confirmedAt: '2026-03-03T10:30:00Z',
      createdAt: '2026-03-03T10:30:00Z',
    ),
    PaymentModel(
      id: 2,
      tenantId: 3,
      tenantName: 'Bob Wilson',
      tenantUnit: 'B202',
      amount: 12000,
      month: 'March 2026',
      method: 'Bank Transfer',
      reference: 'BT789012',
      status: 'confirmed',
      confirmedAt: '2026-03-04T14:20:00Z',
      createdAt: '2026-03-04T14:20:00Z',
    ),
    PaymentModel(
      id: 3,
      tenantId: 2,
      tenantName: 'Jane Doe',
      tenantUnit: 'A101',
      amount: 8000,
      month: 'April 2026',
      method: '',
      reference: '',
      status: 'pending',
      confirmedAt: null,
      createdAt: '2026-03-20T00:00:00Z',
    ),
    PaymentModel(
      id: 4,
      tenantId: 3,
      tenantName: 'Bob Wilson',
      tenantUnit: 'B202',
      amount: 12000,
      month: 'April 2026',
      method: '',
      reference: '',
      status: 'pending',
      confirmedAt: null,
      createdAt: '2026-03-20T00:00:00Z',
    ),
    // Demo landlord penalty
    PaymentModel(
      id: 5,
      tenantId: 0, // special for landlord penalty
      tenantName: 'Landlord Penalty - Leaking Faucet (Req #1)',
      tenantUnit: 'System Charge',
      amount: 1500.0, // 500 * 1day * high(3? wait 2x=1000, but example
      month: 'October 2024',
      method: 'Penalty',
      reference: 'PEN-REQ1-2024-10-03',
      status: 'pending',
      confirmedAt: null,
      createdAt: '2024-10-03T12:00:00Z',
    ),
  ];

  // Sample tenants (for landlord view)
  static final List<TenantModel> tenants = [
    TenantModel(
      id: 2,
      name: 'Jane Doe',
      email: 'tenant@test.com',
      phone: '+254798765432',
      unit: 'A101',
      rentDue: 8000,
      rentPaid: true,
    ),
    TenantModel(
      id: 3,
      name: 'Bob Wilson',
      email: 'bob@test.com',
      phone: '+254734567890',
      unit: 'B202',
      rentDue: 12000,
      rentPaid: true,
    ),
    TenantModel(
      id: 4,
      name: 'Alice Johnson',
      email: 'alice@tenant.com',
      phone: '+254711223344',
      unit: 'C303',
      rentDue: 10000,
      rentPaid: false,
    ),
  ];

  // Sample notifications
  static final List<NotificationModel> notifications = [
    NotificationModel(
      id: 1,
      type: 'request',
      message: 'Jane Doe submitted a new maintenance request',
      read: false,
      createdAt: '2026-03-15T10:30:00Z',
    ),
    NotificationModel(
      id: 2,
      type: 'payment',
      message: 'Bob Wilson paid rent for March 2024',
      read: false,
      createdAt: '2026-03-04T14:20:00Z',
    ),
    NotificationModel(
      id: 3,
      type: 'request',
      message: 'Door lock issue for Jane Doe has been resolved',
      read: true,
      createdAt: '2026-03-12T09:00:00Z',
    ),
  ];
}
