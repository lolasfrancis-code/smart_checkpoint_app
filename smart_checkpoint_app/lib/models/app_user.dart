/// Represents a signed-in user with their role
class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String role; // 'admin' or 'user'

  AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
  });

  /// Returns true if the user has admin privileges
  bool get isAdmin => role == 'admin';
}
