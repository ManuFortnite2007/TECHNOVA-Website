class MembershipPlan {
  final String id;
  final String gymId;
  final String name;
  final int priceCents;
  final String planType;
  final int durationDays;
  final String? allowedWeekdays;
  final bool active;

  const MembershipPlan({
    required this.id,
    required this.gymId,
    required this.name,
    required this.priceCents,
    required this.planType,
    required this.durationDays,
    required this.allowedWeekdays,
    required this.active,
  });

  factory MembershipPlan.fromMap(Map<String, Object?> map) {
    return MembershipPlan(
      id: map['id'] as String,
      gymId: map['gym_id'] as String,
      name: map['name'] as String,
      priceCents: map['price_cents'] as int,
      planType: map['plan_type'] as String,
      durationDays: map['duration_days'] as int,
      allowedWeekdays: map['allowed_weekdays'] as String?,
      active: (map['active'] as int) == 1,
    );
  }
}
