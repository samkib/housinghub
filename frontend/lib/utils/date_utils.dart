import '../models/models.dart';

/// Utility functions for request deadlines and penalties
class DateUtils {
  /// Compute due date: 48 hours after creation
  static DateTime computeDueDate(String createdAtIso) {
    return DateTime.parse(createdAtIso).add(const Duration(hours: 48));
  }

  /// Days overdue (max 30 days)
  static int daysOverdue(DateTime dueDate) {
    final diff = DateTime.now().difference(dueDate).inDays;
    return diff > 0 ? (diff < 30 ? diff : 30) : 0;
  }

  /// Priority multiplier for penalty
  static double priorityMultiplier(String priority) {
    return switch (priority.toLowerCase()) {
      'urgent' => 3.0,
      'high' => 2.0,
      'medium' => 1.0,
      'low' => 0.5,
      _ => 1.0,
    };
  }

  /// Compute penalty amount: base 500 * days * multiplier
  static double computePenalty(RequestModel req, DateTime dueDate) {
    final days = daysOverdue(dueDate);
    if (days == 0) return 0.0;
    return 500 * days * priorityMultiplier(req.priority);
  }

  /// Compute consecutive unpaid months for tenant (count pending payments)
  static int computeUnpaidMonths(
      List<PaymentModel> payments, int tenantId, DateTime now) {
    final tenantPayments =
        payments.where((p) => p.tenantId == tenantId).toList();
    return tenantPayments.where((p) => p.status == 'pending').length;
  }

  /// Late rent penalty: 1000 * months late
  static double computeLateRentPenalty(int months) =>
      months > 0 ? 1000.0 * months : 0.0;
}
