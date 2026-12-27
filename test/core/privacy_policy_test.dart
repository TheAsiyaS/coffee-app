import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the policy on the website is the same as the one in the app', () {
    final app = File('assets/legal/privacy_policy.txt').readAsLinesSync();
    final web = File('web/privacy.html').readAsStringSync();
    for (final line in app) {
      expect(web, contains(line));
    }
  });
}
