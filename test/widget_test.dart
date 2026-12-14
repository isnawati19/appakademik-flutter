import 'package:flutter_test/flutter_test.dart';
import 'package:appakademik/main.dart';

void main() {
  testWidgets('Aplikasi Akademik berhasil ditampilkan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiAkademik());

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Menu Akademik'), findsOneWidget);
  });
}