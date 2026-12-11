import 'package:flutter_test/flutter_test.dart';
import 'package:rdt_english_coach_app/core/config/app_config.dart';

void main() {
  test('coach API is separate from the v1 prefix', () {
    expect(AppConfig.coachBase, endsWith('/api/english-coach'));
    expect(AppConfig.authBase, endsWith('/api/v1/auth'));
  });
}
