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

  test('staff, kitchen and admin accounts always land on the role screen', () {
    for (final type in [UserType.staff, UserType.kitchen, UserType.admin]) {
      expect(redirectFor(_as(type), '/home'), '/role', reason: type.name);
      expect(redirectFor(_as(type), '/top-up'), '/role', reason: type.name);
      expect(redirectFor(_as(type), '/role'), isNull, reason: type.name);
    }
  });

  test('a profile with an unknown account type is refused, not crashed on', () {
    final row = {'id': 'u1', 'email': 'a@b.ae', 'full_name': 'Test', 'mobile': null, 'user_type': 'manager'};
    expect(() => profileFromRow(row), throwsA(isA<ServerFailure>()));
    expect(profileFromRow({...row, 'user_type': 'kitchen'}).userType, UserType.kitchen);
  });
}
