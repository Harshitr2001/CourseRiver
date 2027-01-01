import 'package:courseriver/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('course links must be web addresses', () {
    expect(validateCourseUrl('https://react.dev/learn'), isNull);
    for (final bad in ['', 'react.dev', 'javascript:alert(1)', 'https://', 'ftp://example.com']) {
      expect(validateCourseUrl(bad), isNotNull, reason: bad);
    }
  });

  test('emails, passwords and codes', () {
    expect(validateEmail(' asha@example.com '), isNull);
    expect(validateEmail('asha@example'), isNotNull);
    expect(validateNewPassword('12345'), isNotNull);
    expect(validateNewPassword('123456'), isNull);
    expect(validateCode('012345'), isNull);
    expect(validateCode('12345'), isNotNull);
  });
}
