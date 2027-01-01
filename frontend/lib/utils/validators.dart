/// Form checks that match the server's rules. Each returns an error, or null when valid.
library;

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

String? Function(String?) requireText(String label) =>
    (value) => (value ?? '').trim().isEmpty ? '$label is required.' : null;

String? validateEmail(String? value) =>
    _email.hasMatch((value ?? '').trim()) ? null : 'Enter a valid email address.';

String? validateNewPassword(String? value) =>
    (value ?? '').length < 6 ? 'The password must be at least 6 characters.' : null;

String? validateCode(String? value) =>
    RegExp(r'^\d{6}$').hasMatch(value ?? '') ? null : 'Enter the 6-digit code.';

String? validateCourseUrl(String? value) {
  final url = Uri.tryParse((value ?? '').trim());
  final isWebUrl = url != null && (url.isScheme('http') || url.isScheme('https'));
  return isWebUrl && url.host.isNotEmpty ? null : 'Enter a link that starts with https://.';
}
