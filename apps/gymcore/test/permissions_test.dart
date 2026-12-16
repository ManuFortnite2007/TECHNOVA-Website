import 'package:flutter_test/flutter_test.dart';
import 'package:gymcore_admin/core/auth/app_permissions.dart';

void main() {
  group('GymCoreRole.defaultPermissions', () {
    test('OWNER receives every defined permission', () {
      expect(
        GymCoreRole.defaultPermissions(GymCoreRole.owner),
        AppPermissions.allKeys,
      );
    });

    test('RECEPTIONIST can manage members and memberships but not users', () {
      final permissions =
          GymCoreRole.defaultPermissions(GymCoreRole.receptionist);

      expect(permissions, contains(AppPermissions.membersView.key));
      expect(permissions, contains(AppPermissions.membersManage.key));
      expect(permissions, contains(AppPermissions.membershipsView.key));
      expect(permissions, contains(AppPermissions.accessUse.key));
      expect(permissions, isNot(contains(AppPermissions.usersManage.key)));
    });

    test('SELLER can use POS and cash but has no administration permission', () {
      final permissions =
          GymCoreRole.defaultPermissions(GymCoreRole.seller);

      expect(permissions, contains(AppPermissions.posUse.key));
      expect(permissions, contains(AppPermissions.inventoryView.key));
      expect(permissions, contains(AppPermissions.cashManage.key));
      expect(permissions, isNot(contains(AppPermissions.gymSettingsManage.key)));
    });
  });
}
