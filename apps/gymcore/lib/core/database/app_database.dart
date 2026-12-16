import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models/gym_profile.dart';
import 'models/membership_plan.dart';
import 'models/payment_settings.dart';
import 'models/local_user.dart';
import 'models/member.dart';
import 'models/member_subscription.dart';
import '../auth/app_permissions.dart';
import 'date_utils.dart';

class InitialGymSetup {
  final String gymName;
  final String branchName;
  final String currencyCode;
  final String? logoPath;
  final String themeMode;
  final String themePreset;
  final int gracePeriodDays;
  final int notificationsDaysBefore;
  final int monthlyPriceCents;
  final int monthlyDurationDays;
  final int weeklyPriceCents;
  final int visitPriceCents;
  final bool cashEnabled;
  final bool transferEnabled;
  final bool manualCardEnabled;
  final bool mercadoPagoPointEnabled;

  const InitialGymSetup({
    required this.gymName,
    required this.branchName,
    required this.currencyCode,
    required this.logoPath,
    required this.themeMode,
    required this.themePreset,
    required this.gracePeriodDays,
    required this.notificationsDaysBefore,
    required this.monthlyPriceCents,
    required this.monthlyDurationDays,
    required this.weeklyPriceCents,
    required this.visitPriceCents,
    required this.cashEnabled,
    required this.transferEnabled,
    required this.manualCardEnabled,
    required this.mercadoPagoPointEnabled,
  });
}

class AppDatabase {
  static const _databaseName = 'gymcore.db';
  static const _databaseVersion = 4;

  final Database db;

  AppDatabase._(this.db);

  static Future<AppDatabase> open() async {
    final databasesPath = await getDatabasesPath();
    final path = p.join(databasesPath, _databaseName);

    final database = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createUsersTable(db);

        await db.execute('''
          CREATE TABLE gym_profile (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            branch_name TEXT NOT NULL,
            currency_code TEXT NOT NULL,
            logo_path TEXT,
            theme_mode TEXT NOT NULL,
            theme_preset TEXT NOT NULL,
            grace_period_days INTEGER NOT NULL DEFAULT 3,
            notifications_days_before INTEGER NOT NULL DEFAULT 3,
            receipt_enabled INTEGER NOT NULL DEFAULT 1,
            access_enabled INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE payment_settings (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            cash_enabled INTEGER NOT NULL DEFAULT 1,
            transfer_enabled INTEGER NOT NULL DEFAULT 0,
            manual_card_enabled INTEGER NOT NULL DEFAULT 0,
            mercado_pago_point_enabled INTEGER NOT NULL DEFAULT 0,
            mercado_pago_terminal_model TEXT NOT NULL DEFAULT 'POINT_SMART_2',
            mercado_pago_status TEXT NOT NULL DEFAULT 'NOT_CONFIGURED',
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE membership_plans (
            id TEXT PRIMARY KEY,
            gym_id TEXT NOT NULL,
            name TEXT NOT NULL,
            price_cents INTEGER NOT NULL,
            plan_type TEXT NOT NULL,
            duration_days INTEGER NOT NULL,
            allowed_weekdays TEXT,
            active INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (gym_id) REFERENCES gym_profile(id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_membership_plans_gym '
          'ON membership_plans(gym_id)',
        );

        await _createUserPermissionsTable(db);
        await _createMembersTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createUsersTable(db);
        }

        if (oldVersion < 3) {
          await _createUserPermissionsTable(db);
        }

        if (oldVersion < 4) {
          await _createMembersTables(db);
        }
      },
    );

    return AppDatabase._(database);
  }

  static Future<void> _createUsersTable(
    DatabaseExecutor db,
  ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        gym_id TEXT,
        full_name TEXT NOT NULL,
        username TEXT NOT NULL COLLATE NOCASE UNIQUE,
        email TEXT COLLATE NOCASE UNIQUE,
        password_salt TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (gym_id) REFERENCES gym_profile(id)
          ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_gym '
      'ON users(gym_id)',
    );

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_users_role '
      'ON users(role)',
    );
  }


  static Future<void> _createUserPermissionsTable(
    DatabaseExecutor db,
  ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS user_permissions (
        user_id TEXT NOT NULL,
        permission_key TEXT NOT NULL,
        allowed INTEGER NOT NULL DEFAULT 1,
        PRIMARY KEY (user_id, permission_key),
        FOREIGN KEY (user_id) REFERENCES users(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_user_permissions_user '
      'ON user_permissions(user_id)',
    );
  }


  static Future<void> _createMembersTables(
    DatabaseExecutor db,
  ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS members (
        id TEXT PRIMARY KEY,
        gym_id TEXT NOT NULL,
        member_number TEXT NOT NULL UNIQUE,
        full_name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        birth_date TEXT,
        notes TEXT,
        active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (gym_id) REFERENCES gym_profile(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_members_gym '
      'ON members(gym_id)',
    );

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_members_name '
      'ON members(full_name COLLATE NOCASE)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS member_subscriptions (
        id TEXT PRIMARY KEY,
        gym_id TEXT NOT NULL,
        member_id TEXT NOT NULL,
        plan_id TEXT NOT NULL,
        plan_name_snapshot TEXT NOT NULL,
        duration_days_snapshot INTEGER NOT NULL,
        plan_type_snapshot TEXT NOT NULL,
        allowed_weekdays_snapshot TEXT,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        price_paid_cents INTEGER NOT NULL,
        payment_method TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'ACTIVE',
        created_by_user_id TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (gym_id) REFERENCES gym_profile(id)
          ON DELETE CASCADE,
        FOREIGN KEY (member_id) REFERENCES members(id)
          ON DELETE CASCADE,
        FOREIGN KEY (plan_id) REFERENCES membership_plans(id)
          ON DELETE RESTRICT,
        FOREIGN KEY (created_by_user_id) REFERENCES users(id)
          ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_subscriptions_member '
      'ON member_subscriptions(member_id, end_date)',
    );

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_subscriptions_gym '
      'ON member_subscriptions(gym_id)',
    );
  }

  Future<bool> get hasOwnerAccount async {
    final result = await db.rawQuery(
      "SELECT COUNT(*) AS total FROM users "
      "WHERE role = 'OWNER' AND active = 1",
    );

    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  Future<bool> usernameExists(
    String username,
  ) async {
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'LOWER(username) = ?',
      whereArgs: [username.toLowerCase()],
      limit: 1,
    );

    return rows.isNotEmpty;
  }

  Future<bool> emailExists(
    String email,
  ) async {
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase()],
      limit: 1,
    );

    return rows.isNotEmpty;
  }

  Future<LocalUser> createOwnerUser({
    required String fullName,
    required String username,
    String? email,
    required String passwordSalt,
    required String passwordHash,
  }) async {
    final now =
        DateTime.now().toUtc().toIso8601String();

    final id =
        'usr_${DateTime.now().microsecondsSinceEpoch}';

    final profile = await getGymProfile();

    await db.insert(
      'users',
      {
        'id': id,
        'gym_id': profile?.id,
        'full_name': fullName,
        'username': username,
        'email': email,
        'password_salt': passwordSalt,
        'password_hash': passwordHash,
        'role': GymCoreRole.owner,
        'active': 1,
        'created_at': now,
        'updated_at': now,
      },
    );

    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return LocalUser.fromMap(rows.first);
  }

  Future<bool> usernameExistsForOtherUser(
    String username,
    String userId,
  ) async {
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'LOWER(username) = ? AND id <> ?',
      whereArgs: [username.toLowerCase(), userId],
      limit: 1,
    );

    return rows.isNotEmpty;
  }

  Future<bool> emailExistsForOtherUser(
    String email,
    String userId,
  ) async {
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'LOWER(email) = ? AND id <> ?',
      whereArgs: [email.toLowerCase(), userId],
      limit: 1,
    );

    return rows.isNotEmpty;
  }

  Future<LocalUser> createStaffUser({
    required String fullName,
    required String username,
    String? email,
    required String passwordSalt,
    required String passwordHash,
    required String role,
    required Set<String> permissions,
  }) async {
    final profile = await getGymProfile();

    if (profile == null) {
      throw StateError('No hay un gimnasio configurado.');
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final id = 'usr_${DateTime.now().microsecondsSinceEpoch}';

    await db.transaction((txn) async {
      await txn.insert('users', {
        'id': id,
        'gym_id': profile.id,
        'full_name': fullName,
        'username': username,
        'email': email,
        'password_salt': passwordSalt,
        'password_hash': passwordHash,
        'role': role,
        'active': 1,
        'created_at': now,
        'updated_at': now,
      });

      await _replacePermissions(
        txn,
        userId: id,
        permissions: permissions,
      );
    });

    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return LocalUser.fromMap(rows.first);
  }

  Future<List<LocalUser>> getUsers() async {
    final profile = await getGymProfile();

    final rows = await db.query(
      'users',
      where: profile == null ? null : '(gym_id = ? OR gym_id IS NULL)',
      whereArgs: profile == null ? null : [profile.id],
      orderBy:
          "CASE role WHEN 'OWNER' THEN 0 ELSE 1 END, full_name COLLATE NOCASE",
    );

    return rows.map(LocalUser.fromMap).toList(growable: false);
  }

  Future<LocalUser?> getUserById(String userId) async {
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    return rows.isEmpty ? null : LocalUser.fromMap(rows.first);
  }

  Future<bool> hasStoredPermissionConfiguration(String userId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM user_permissions WHERE user_id = ?',
      [userId],
    );

    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  Future<Set<String>> getUserPermissions(String userId) async {
    final rows = await db.query(
      'user_permissions',
      columns: ['permission_key'],
      where: 'user_id = ? AND allowed = 1',
      whereArgs: [userId],
    );

    return rows
        .map((row) => row['permission_key'] as String)
        .toSet();
  }

  static Future<void> _replacePermissions(
    DatabaseExecutor executor, {
    required String userId,
    required Set<String> permissions,
  }) async {
    await executor.delete(
      'user_permissions',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    for (final permission in AppPermissions.all) {
      await executor.insert('user_permissions', {
        'user_id': userId,
        'permission_key': permission.key,
        'allowed': permissions.contains(permission.key) ? 1 : 0,
      });
    }
  }

  Future<void> updateStaffUser({
    required String userId,
    required String fullName,
    required String username,
    String? email,
    required String role,
    required bool active,
    required Set<String> permissions,
  }) async {
    final existing = await getUserById(userId);

    if (existing == null) {
      throw StateError('El usuario no existe.');
    }

    if (existing.role == GymCoreRole.owner) {
      throw StateError('La cuenta propietaria está protegida.');
    }

    final now = DateTime.now().toUtc().toIso8601String();

    await db.transaction((txn) async {
      await txn.update(
        'users',
        {
          'full_name': fullName,
          'username': username,
          'email': email,
          'role': role,
          'active': active ? 1 : 0,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: [userId],
      );

      await _replacePermissions(
        txn,
        userId: userId,
        permissions: permissions,
      );
    });
  }

  Future<void> updateUserPassword({
    required String userId,
    required String passwordSalt,
    required String passwordHash,
  }) async {
    await db.update(
      'users',
      {
        'password_salt': passwordSalt,
        'password_hash': passwordHash,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<LocalUser?> findUserForLogin(
    String identifier,
  ) async {
    final rows = await db.query(
      'users',
      where:
          '(LOWER(username) = ? OR LOWER(email) = ?) '
          'AND active = 1',
      whereArgs: [
        identifier.toLowerCase(),
        identifier.toLowerCase(),
      ],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return LocalUser.fromMap(rows.first);
  }

  Future<(String, String)?> getUserPasswordData(
    String userId,
  ) async {
    final rows = await db.query(
      'users',
      columns: [
        'password_salt',
        'password_hash',
      ],
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return (
      rows.first['password_salt'] as String,
      rows.first['password_hash'] as String,
    );
  }

  Future<LocalUser?> getOwnerUser() async {
    final rows = await db.query(
      'users',
      where: "role = 'OWNER' AND active = 1",
      orderBy: 'created_at ASC',
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return LocalUser.fromMap(rows.first);
  }

  Future<bool> get isConfigured async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM gym_profile',
    );

    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  Future<GymProfile?> getGymProfile() async {
    final rows = await db.query('gym_profile', limit: 1);
    return rows.isEmpty ? null : GymProfile.fromMap(rows.first);
  }

  Future<PaymentSettings?> getPaymentSettings() async {
    final rows = await db.query(
      'payment_settings',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    return rows.isEmpty ? null : PaymentSettings.fromMap(rows.first);
  }

  Future<List<MembershipPlan>> getMembershipPlans() async {
    final rows = await db.query(
      'membership_plans',
      orderBy: 'name COLLATE NOCASE',
    );

    return rows.map(MembershipPlan.fromMap).toList(growable: false);
  }

  Future<void> createInitialSetup(InitialGymSetup setup) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final gymId = 'gym_${DateTime.now().microsecondsSinceEpoch}';

    await db.transaction((txn) async {
      await txn.insert('gym_profile', {
        'id': gymId,
        'name': setup.gymName.trim(),
        'branch_name': setup.branchName.trim(),
        'currency_code': setup.currencyCode,
        'logo_path': setup.logoPath,
        'theme_mode': setup.themeMode,
        'theme_preset': setup.themePreset,
        'grace_period_days': setup.gracePeriodDays,
        'notifications_days_before': setup.notificationsDaysBefore,
        'receipt_enabled': 1,
        'access_enabled': 1,
        'created_at': now,
        'updated_at': now,
      });

      await txn.update(
        'users',
        {
          'gym_id': gymId,
          'updated_at': now,
        },
        where: 'gym_id IS NULL',
      );

      await txn.insert('payment_settings', {
        'id': 1,
        'cash_enabled': setup.cashEnabled ? 1 : 0,
        'transfer_enabled': setup.transferEnabled ? 1 : 0,
        'manual_card_enabled': setup.manualCardEnabled ? 1 : 0,
        'mercado_pago_point_enabled': setup.mercadoPagoPointEnabled ? 1 : 0,
        'mercado_pago_terminal_model': 'POINT_SMART_2',
        'mercado_pago_status': 'NOT_CONFIGURED',
        'created_at': now,
        'updated_at': now,
      });

      final plans = <Map<String, Object?>>[
        {
          'id': '${gymId}_monthly',
          'gym_id': gymId,
          'name': 'Mensual',
          'price_cents': setup.monthlyPriceCents,
          'plan_type': 'DAYS',
          'duration_days': setup.monthlyDurationDays,
          'allowed_weekdays': null,
          'active': 1,
          'created_at': now,
          'updated_at': now,
        },
        {
          'id': '${gymId}_weekly',
          'gym_id': gymId,
          'name': 'Semanal',
          'price_cents': setup.weeklyPriceCents,
          'plan_type': 'WEEKDAYS',
          'duration_days': 5,
          'allowed_weekdays': '1,2,3,4,5',
          'active': 1,
          'created_at': now,
          'updated_at': now,
        },
        {
          'id': '${gymId}_visit',
          'gym_id': gymId,
          'name': 'Visita',
          'price_cents': setup.visitPriceCents,
          'plan_type': 'DAY_PASS',
          'duration_days': 1,
          'allowed_weekdays': null,
          'active': 1,
          'created_at': now,
          'updated_at': now,
        },
      ];

      for (final plan in plans) {
        await txn.insert('membership_plans', plan);
      }
    });
  }

  Future<void> updateGeneral({
    required String name,
    required String branchName,
    required String currencyCode,
    String? logoPath,
  }) async {
    final profile = await getGymProfile();
    if (profile == null) return;

    await db.update(
      'gym_profile',
      {
        'name': name.trim(),
        'branch_name': branchName.trim(),
        'currency_code': currencyCode,
        'logo_path': logoPath,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> updateAppearance({
    required String themeMode,
    required String themePreset,
  }) async {
    final profile = await getGymProfile();
    if (profile == null) return;

    await db.update(
      'gym_profile',
      {
        'theme_mode': themeMode,
        'theme_preset': themePreset,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> updateOperationalSettings({
    required int gracePeriodDays,
    required int notificationsDaysBefore,
  }) async {
    final profile = await getGymProfile();
    if (profile == null) return;

    await db.update(
      'gym_profile',
      {
        'grace_period_days': gracePeriodDays,
        'notifications_days_before': notificationsDaysBefore,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [profile.id],
    );
  }

  Future<void> updatePaymentSettings({
    required bool cashEnabled,
    required bool transferEnabled,
    required bool manualCardEnabled,
    required bool mercadoPagoPointEnabled,
  }) async {
    await db.update(
      'payment_settings',
      {
        'cash_enabled': cashEnabled ? 1 : 0,
        'transfer_enabled': transferEnabled ? 1 : 0,
        'manual_card_enabled': manualCardEnabled ? 1 : 0,
        'mercado_pago_point_enabled': mercadoPagoPointEnabled ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }


  Future<String> _nextMemberNumber(
    DatabaseExecutor executor,
  ) async {
    final rows = await executor.rawQuery(
      "SELECT member_number FROM members "
      "WHERE member_number LIKE 'SOC-%' "
      "ORDER BY member_number DESC LIMIT 1",
    );

    var next = 1;
    if (rows.isNotEmpty) {
      final current = rows.first['member_number'] as String;
      final number = int.tryParse(current.replaceFirst('SOC-', ''));
      if (number != null) next = number + 1;
    }

    return 'SOC-${next.toString().padLeft(6, '0')}';
  }

  Future<Member> createMember({
    required String fullName,
    String? phone,
    String? email,
    String? birthDate,
    String? notes,
  }) async {
    final profile = await getGymProfile();
    if (profile == null) {
      throw StateError('No hay un gimnasio configurado.');
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final id = 'mem_${DateTime.now().microsecondsSinceEpoch}';

    await db.transaction((txn) async {
      final memberNumber = await _nextMemberNumber(txn);
      await txn.insert('members', {
        'id': id,
        'gym_id': profile.id,
        'member_number': memberNumber,
        'full_name': fullName.trim(),
        'phone': _nullIfBlank(phone),
        'email': _nullIfBlank(email)?.toLowerCase(),
        'birth_date': _nullIfBlank(birthDate),
        'notes': _nullIfBlank(notes),
        'active': 1,
        'created_at': now,
        'updated_at': now,
      });
    });

    final member = await getMemberById(id);
    if (member == null) {
      throw StateError('No se pudo crear el socio.');
    }
    return member;
  }

  Future<void> updateMember({
    required String memberId,
    required String fullName,
    String? phone,
    String? email,
    String? birthDate,
    String? notes,
    required bool active,
  }) async {
    await db.update(
      'members',
      {
        'full_name': fullName.trim(),
        'phone': _nullIfBlank(phone),
        'email': _nullIfBlank(email)?.toLowerCase(),
        'birth_date': _nullIfBlank(birthDate),
        'notes': _nullIfBlank(notes),
        'active': active ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [memberId],
    );
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Future<Member?> getMemberById(String memberId) async {
    final rows = await db.query(
      'members',
      where: 'id = ?',
      whereArgs: [memberId],
      limit: 1,
    );

    return rows.isEmpty ? null : Member.fromMap(rows.first);
  }

  Future<List<MemberSummary>> getMemberSummaries({
    String search = '',
  }) async {
    final profile = await getGymProfile();
    if (profile == null) return const [];

    final query = search.trim().toLowerCase();
    final rows = await db.rawQuery('''
      SELECT
        m.*,
        s.plan_name_snapshot AS current_plan_name,
        s.end_date AS current_end_date
      FROM members m
      LEFT JOIN member_subscriptions s
        ON s.id = (
          SELECT s2.id
          FROM member_subscriptions s2
          WHERE s2.member_id = m.id
            AND s2.status <> 'CANCELLED'
          ORDER BY s2.end_date DESC, s2.created_at DESC
          LIMIT 1
        )
      WHERE m.gym_id = ?
        AND (
          ? = '' OR
          LOWER(m.full_name) LIKE ? OR
          LOWER(m.member_number) LIKE ? OR
          LOWER(COALESCE(m.phone, '')) LIKE ? OR
          LOWER(COALESCE(m.email, '')) LIKE ?
        )
      ORDER BY m.active DESC, m.full_name COLLATE NOCASE
    ''', [
      profile.id,
      query,
      '%$query%',
      '%$query%',
      '%$query%',
      '%$query%',
    ]);

    final graceDays = profile.gracePeriodDays;
    final today = dateOnly(DateTime.now());

    return rows.map((row) {
      final member = Member.fromMap(row);
      final endText = row['current_end_date'] as String?;
      String status;

      if (!member.active) {
        status = 'INACTIVE';
      } else if (endText == null) {
        status = 'NONE';
      } else {
        final end = parseIsoDate(endText);
        if (!today.isAfter(end)) {
          status = 'ACTIVE';
        } else if (!today.isAfter(
          end.add(Duration(days: graceDays)),
        )) {
          status = 'GRACE';
        } else {
          status = 'EXPIRED';
        }
      }

      return MemberSummary(
        member: member,
        membershipStatus: status,
        planName: row['current_plan_name'] as String?,
        membershipEndDate: endText,
      );
    }).toList(growable: false);
  }

  Future<List<MemberSubscription>> getMemberSubscriptions(
    String memberId,
  ) async {
    final rows = await db.query(
      'member_subscriptions',
      where: 'member_id = ?',
      whereArgs: [memberId],
      orderBy: 'start_date DESC, created_at DESC',
    );

    return rows
        .map(MemberSubscription.fromMap)
        .toList(growable: false);
  }

  Future<MemberSubscription?> getLatestSubscription(
    String memberId,
  ) async {
    final rows = await db.query(
      'member_subscriptions',
      where: "member_id = ? AND status <> 'CANCELLED'",
      whereArgs: [memberId],
      orderBy: 'end_date DESC, created_at DESC',
      limit: 1,
    );

    return rows.isEmpty
        ? null
        : MemberSubscription.fromMap(rows.first);
  }

  Future<MemberSubscription> addSubscription({
    required String memberId,
    required String planId,
    required String paymentMethod,
    required String createdByUserId,
  }) async {
    final profile = await getGymProfile();
    if (profile == null) {
      throw StateError('No hay un gimnasio configurado.');
    }

    final member = await getMemberById(memberId);
    if (member == null) {
      throw StateError('El socio no existe.');
    }

    if (!member.active) {
      throw StateError('El socio está inactivo.');
    }

    final planRows = await db.query(
      'membership_plans',
      where: 'id = ? AND gym_id = ? AND active = 1',
      whereArgs: [planId, profile.id],
      limit: 1,
    );

    if (planRows.isEmpty) {
      throw StateError('El plan no está disponible.');
    }

    final plan = MembershipPlan.fromMap(planRows.first);
    final latest = await getLatestSubscription(memberId);
    final today = dateOnly(DateTime.now());

    DateTime startDate = today;
    if (latest != null) {
      final latestEnd = parseIsoDate(latest.endDate);
      if (!latestEnd.isBefore(today)) {
        startDate = latestEnd.add(const Duration(days: 1));
      }
    }

    final endDate = _calculatePlanEndDate(
      startDate: startDate,
      plan: plan,
    );

    final now = DateTime.now().toUtc().toIso8601String();
    final id = 'sub_${DateTime.now().microsecondsSinceEpoch}';

    await db.insert('member_subscriptions', {
      'id': id,
      'gym_id': profile.id,
      'member_id': memberId,
      'plan_id': plan.id,
      'plan_name_snapshot': plan.name,
      'duration_days_snapshot': plan.durationDays,
      'plan_type_snapshot': plan.planType,
      'allowed_weekdays_snapshot': plan.allowedWeekdays,
      'start_date': toIsoDate(startDate),
      'end_date': toIsoDate(endDate),
      'price_paid_cents': plan.priceCents,
      'payment_method': paymentMethod,
      'status': 'ACTIVE',
      'created_by_user_id': createdByUserId,
      'created_at': now,
      'updated_at': now,
    });

    final rows = await db.query(
      'member_subscriptions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return MemberSubscription.fromMap(rows.first);
  }

  DateTime _calculatePlanEndDate({
    required DateTime startDate,
    required MembershipPlan plan,
  }) {
    if (plan.planType == 'DAY_PASS') {
      return startDate;
    }

    if (plan.planType == 'WEEKDAYS') {
      final allowed = (plan.allowedWeekdays ?? '1,2,3,4,5')
          .split(',')
          .map(int.tryParse)
          .whereType<int>()
          .toSet();

      var current = startDate;
      var counted = allowed.contains(current.weekday) ? 1 : 0;

      while (counted < plan.durationDays) {
        current = current.add(const Duration(days: 1));
        if (allowed.contains(current.weekday)) {
          counted++;
        }
      }

      return current;
    }

    final days = plan.durationDays <= 0 ? 1 : plan.durationDays;
    return startDate.add(Duration(days: days - 1));
  }

  Future<void> cancelSubscription(String subscriptionId) async {
    await db.update(
      'member_subscriptions',
      {
        'status': 'CANCELLED',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [subscriptionId],
    );
  }

  Future<MembershipPlan> createMembershipPlan({
    required String name,
    required int priceCents,
    required String planType,
    required int durationDays,
    String? allowedWeekdays,
  }) async {
    final profile = await getGymProfile();
    if (profile == null) {
      throw StateError('No hay un gimnasio configurado.');
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final id = 'plan_${DateTime.now().microsecondsSinceEpoch}';

    await db.insert('membership_plans', {
      'id': id,
      'gym_id': profile.id,
      'name': name.trim(),
      'price_cents': priceCents,
      'plan_type': planType,
      'duration_days': durationDays,
      'allowed_weekdays': allowedWeekdays,
      'active': 1,
      'created_at': now,
      'updated_at': now,
    });

    final rows = await db.query(
      'membership_plans',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return MembershipPlan.fromMap(rows.first);
  }

  Future<void> updateMembershipPlan({
    required String planId,
    required String name,
    required int priceCents,
    required String planType,
    required int durationDays,
    String? allowedWeekdays,
    required bool active,
  }) async {
    await db.update(
      'membership_plans',
      {
        'name': name.trim(),
        'price_cents': priceCents,
        'plan_type': planType,
        'duration_days': durationDays,
        'allowed_weekdays': allowedWeekdays,
        'active': active ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [planId],
    );
  }

  Future<List<MemberSummary>> getExpiringMemberSummaries({
    int days = 7,
  }) async {
    final all = await getMemberSummaries();
    final today = dateOnly(DateTime.now());
    final limit = today.add(Duration(days: days));

    final result = all.where((summary) {
      final endText = summary.membershipEndDate;
      if (endText == null) return false;
      final end = parseIsoDate(endText);
      return !end.isBefore(today) && !end.isAfter(limit);
    }).toList(growable: false);

    result.sort(
      (a, b) => a.membershipEndDate!
          .compareTo(b.membershipEndDate!),
    );
    return result;
  }

  Future<Map<String, int>> getMemberMetrics() async {
    final summaries = await getMemberSummaries();
    var active = 0;
    var grace = 0;
    var expired = 0;
    var none = 0;
    var inactive = 0;

    for (final item in summaries) {
      switch (item.membershipStatus) {
        case 'ACTIVE':
          active++;
          break;
        case 'GRACE':
          grace++;
          break;
        case 'EXPIRED':
          expired++;
          break;
        case 'NONE':
          none++;
          break;
        default:
          inactive++;
      }
    }

    return {
      'total': summaries.length,
      'active': active,
      'grace': grace,
      'expired': expired,
      'none': none,
      'inactive': inactive,
    };
  }

  Future<void> close() => db.close();
}
