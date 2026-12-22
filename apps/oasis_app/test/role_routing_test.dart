import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/app/router.dart';
import 'package:oasis_app/core/data/supabase_backend.dart';
import 'package:oasis_core/oasis_core.dart';

UserProfile _as(UserType type) => UserProfile(id: 'u1', email: 'a@b.ae', fullName: 'Test', userType: type);

void main() {
  test('signed-out visitors only reach the sign-in flow', () {
    expect(redirectFor(null, '/home'), '/sign-in');
    expect(redirectFor(null, '/role'), '/sign-in');
    expect(redirectFor(null, '/verify'), isNull);
  });

  test('guests use the guest app and never see the role screen', () {
    expect(redirectFor(_as(UserType.guest), '/home'), isNull);
    expect(redirectFor(_as(UserType.guest), '/verify'), '/home');
    expect(redirectFor(_as(UserType.guest), '/role'), '/home');
  });

  test('staff use the staff app only', () {
    final staff = _as(UserType.staff);
    expect(redirectFor(staff, '/home'), '/staff');
    expect(redirectFor(staff, '/top-up'), '/staff');
    expect(redirectFor(staff, '/role'), '/staff');
    expect(redirectFor(staff, '/staff'), isNull);
    expect(redirectFor(staff, '/staff/cash'), isNull);
    expect(redirectFor(staff, '/splash'), isNull);
  });

  test('guests never reach staff screens', () {
    expect(redirectFor(_as(UserType.guest), '/staff'), '/home');
    expect(redirectFor(_as(UserType.guest), '/staff/scan'), '/home');
    expect(redirectFor(_as(UserType.guest), '/staffroom'), isNull);
  });

  test('kitchen and admin accounts land on the role screen', () {
    for (final type in [UserType.kitchen, UserType.admin]) {
      expect(redirectFor(_as(type), '/home'), '/role', reason: type.name);
      expect(redirectFor(_as(type), '/staff'), '/role', reason: type.name);
      expect(redirectFor(_as(type), '/role'), isNull, reason: type.name);
    }
  });

  test('a profile with an unknown account type is refused, not crashed on', () {
    final row = {'id': 'u1', 'email': 'a@b.ae', 'full_name': 'Test', 'mobile': null, 'user_type': 'manager'};
    expect(() => profileFromRow(row), throwsA(isA<ServerFailure>()));
    expect(profileFromRow({...row, 'user_type': 'kitchen'}).userType, UserType.kitchen);
  });
}
