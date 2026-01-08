enum UserRole {
  admin,
  user,
}

UserRole parseUserRole(String? value) {
  final normalized = (value ?? '').trim().toLowerCase();
  return normalized == 'admin' ? UserRole.admin : UserRole.user;
}
