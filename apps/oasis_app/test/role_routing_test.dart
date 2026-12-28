import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/data/supabase_backend.dart';
import 'package:oasis_core/oasis_core.dart';

UserProfile _as(UserType type) => UserProfile(id: 'u1', email: 'a@b.ae', fullName: 'Test', userType: type);

void main() {
  test('signed-out visitors only reach the sign-in flow', () {
    expect(redirectFor(null, '/home'), '/sign-in');
    expect(redirectFor(null, '/admin'), '/sign-in');
    expect(redirectFor(null, '/verify'), isNull);
  });

  test('guests use the guest app and never see the admin panel', () {
    expect(redirectFor(_as(UserType.guest), '/explore'), isNull);
    expect(redirectFor(_as(UserType.guest), '/home'), '/explore');
    expect(redirectFor(_as(UserType.guest), '/verify'), '/explore');
    expect(redirectFor(_as(UserType.guest), '/admin/users'), '/explore');
  });

  test('staff use the staff app only', () {
    final staff = _as(UserType.staff);
    expect(redirectFor(staff, '/home'), '/staff');
    expect(redirectFor(staff, '/top-up'), '/staff');
    expect(redirectFor(staff, '/admin'), '/staff');
    expect(redirectFor(staff, '/staff'), isNull);
    expect(redirectFor(staff, '/staff/cash'), isNull);
    expect(redirectFor(staff, '/splash'), isNull);
  });

  test('guests never reach staff screens', () {
    expect(redirectFor(_as(UserType.guest), '/staff'), '/explore');
    expect(redirectFor(_as(UserType.guest), '/staff/scan'), '/explore');
    expect(redirectFor(_as(UserType.guest), '/staffroom'), isNull);
    expect(redirectFor(_as(UserType.guest), '/kitchen'), '/explore');
  });

  test('kitchen accounts use the kitchen board only', () {
    final chef = _as(UserType.kitchen);
    expect(redirectFor(chef, '/home'), '/kitchen');
    expect(redirectFor(chef, '/staff'), '/kitchen');
    expect(redirectFor(chef, '/kitchen'), isNull);
    expect(redirectFor(chef, '/kitchen/stock'), isNull);
  });

  test('admin accounts use the admin panel only', () {
    final admin = _as(UserType.admin);
    expect(redirectFor(admin, '/home'), '/admin');
    expect(redirectFor(admin, '/kitchen'), '/admin');
    expect(redirectFor(admin, '/admin'), isNull);
    expect(redirectFor(admin, '/admin/users/u2'), isNull);
    expect(redirectFor(admin, '/administrator'), '/admin');
  });

  test('a profile with an unknown account type is refused, not crashed on', () {
    final row = {'id': 'u1', 'email': 'a@b.ae', 'full_name': 'Test', 'mobile': null, 'user_type': 'manager'};
    expect(() => profileFromRow(row), throwsA(isA<ServerFailure>()));
    expect(profileFromRow({...row, 'user_type': 'kitchen'}).userType, UserType.kitchen);
  });
}
