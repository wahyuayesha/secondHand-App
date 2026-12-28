import 'package:flutter_test/flutter_test.dart';
import 'package:gdgoc/app/routes/app_pages.dart';

void main() {
  test('rute awal adalah splash', () {
    expect(appPages.first.name, Routes.splash);
  });
}
