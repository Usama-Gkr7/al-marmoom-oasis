enum UserType { guest, staff, kitchen, admin }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.mobile,
    this.userType = UserType.guest,
    this.referralCode,
  });

  final String id;
  final String email;
  final String fullName;
  final String? mobile;
  final UserType userType;

  /// Code this guest shares with friends.
  final String? referralCode;

  UserProfile copyWith({UserType? userType}) => UserProfile(
    id: id,
    email: email,
    fullName: fullName,
    mobile: mobile,
    userType: userType ?? this.userType,
    referralCode: referralCode,
  );

  String get firstName => fullName.trim().split(' ').first;
  String get initial => fullName.trim().isEmpty ? 'G' : fullName.trim()[0].toUpperCase();
}
