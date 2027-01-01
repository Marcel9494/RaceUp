import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/user/user_initials.dart';

void main() {
  test('nimmt den ersten und letzten Namen', () {
    expect(userInitials('Lena'), 'L');
    expect(userInitials('lena müller'), 'LM');
    expect(userInitials(' Lena  Marie Müller '), 'LM');
    expect(userInitials(''), '');
  });
}
