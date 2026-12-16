class Member {
  final String id;
  final String gymId;
  final String memberNumber;
  final String fullName;
  final String? phone;
  final String? email;
  final String? birthDate;
  final String? notes;
  final bool active;
  final String createdAt;
  final String updatedAt;

  const Member({
    required this.id,
    required this.gymId,
    required this.memberNumber,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.birthDate,
    required this.notes,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Member.fromMap(Map<String, Object?> map) {
    return Member(
      id: map['id'] as String,
      gymId: map['gym_id'] as String,
      memberNumber: map['member_number'] as String,
      fullName: map['full_name'] as String,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      birthDate: map['birth_date'] as String?,
      notes: map['notes'] as String?,
      active: (map['active'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class MemberSummary {
  final Member member;
  final String membershipStatus;
  final String? planName;
  final String? membershipEndDate;

  const MemberSummary({
    required this.member,
    required this.membershipStatus,
    required this.planName,
    required this.membershipEndDate,
  });
}
