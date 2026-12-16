class MemberSubscription {
  final String id;
  final String gymId;
  final String memberId;
  final String planId;
  final String planNameSnapshot;
  final int durationDaysSnapshot;
  final String planTypeSnapshot;
  final String? allowedWeekdaysSnapshot;
  final String startDate;
  final String endDate;
  final int pricePaidCents;
  final String paymentMethod;
  final String status;
  final String? createdByUserId;
  final String createdAt;
  final String updatedAt;

  const MemberSubscription({
    required this.id,
    required this.gymId,
    required this.memberId,
    required this.planId,
    required this.planNameSnapshot,
    required this.durationDaysSnapshot,
    required this.planTypeSnapshot,
    required this.allowedWeekdaysSnapshot,
    required this.startDate,
    required this.endDate,
    required this.pricePaidCents,
    required this.paymentMethod,
    required this.status,
    required this.createdByUserId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MemberSubscription.fromMap(Map<String, Object?> map) {
    return MemberSubscription(
      id: map['id'] as String,
      gymId: map['gym_id'] as String,
      memberId: map['member_id'] as String,
      planId: map['plan_id'] as String,
      planNameSnapshot: map['plan_name_snapshot'] as String,
      durationDaysSnapshot: map['duration_days_snapshot'] as int,
      planTypeSnapshot: map['plan_type_snapshot'] as String,
      allowedWeekdaysSnapshot: map['allowed_weekdays_snapshot'] as String?,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      pricePaidCents: map['price_paid_cents'] as int,
      paymentMethod: map['payment_method'] as String,
      status: map['status'] as String,
      createdByUserId: map['created_by_user_id'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
