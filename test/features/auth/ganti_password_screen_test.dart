import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/core/theme/app_theme.dart';
import 'package:pedulilingkungan/features/auth/data/auth_repository.dart';
import 'package:pedulilingkungan/features/auth/screens/ganti_password_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeAuthRepository extends AuthRepository {
  bool harusGagalSaatIni = false;
  bool harusGagalSama = false;
  bool berhasil = true;
  String? passwordSaatIniDipanggil;
  String? passwordBaruDipanggil;

  @override
  Future<void> gantiPassword({
    required String passwordSaatIni,
    required String passwordBaru,
  }) async {
    passwordSaatIniDipanggil = passwordSaatIni;
    passwordBaruDipanggil = passwordBaru;

    if (harusGagalSaatIni) {
      throw const AuthException('Password saat ini salah.');
    }
    if (harusGagalSama) {
      throw const AuthException(
        'Password baru tidak boleh sama dengan password saat ini.',
      );
    }
    if (!berhasil) {
      throw const AuthException('Terjadi kesalahan autentikasi.');
    }
  }
}

void main() {
  Widget buildWidget({required AuthRepository repo}) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: GantiPasswordScreen(repository: repo),
    );
  }

  group('Layar 27 (Ganti Password) UI Elements', () {
    testWidgets('menampilkan komponen UI sesuai spesifikasi', (tester) async {
      final fakeRepo = FakeAuthRepository();
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      // Top bar
      expect(find.text('Ganti Password'), findsOneWidget);
      expect(find.text('Kembali'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      // Kartu informasi
      expect(
        find.text(
          'Masukkan password saat ini untuk verifikasi, lalu buat password baru minimal 6 karakter.',
        ),
        findsOneWidget,
      );

      // 3 Kolom input & hint
      expect(find.text('Password saat ini'), findsOneWidget);
      expect(find.text('Masukkan password saat ini'), findsOneWidget);

      expect(find.text('Password baru'), findsOneWidget);
      expect(find.text('Minimal 6 karakter'), findsOneWidget);

      expect(find.text('Ulangi password baru'), findsOneWidget);
      expect(find.text('Ketik ulang password baru'), findsOneWidget);

      // Ikon toggle visibility (3 tombol mata)
      expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(3));

      // Sticky bottom bar button
      expect(find.text('Simpan Password Baru'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('dapat mengubah visibilitas password lewat ikon mata',
        (tester) async {
      final fakeRepo = FakeAuthRepository();
      await tester.pumpWidget(buildWidget(repo: fakeRepo));
      await tester.pumpAndSettle();

      // Klik mata pertama
      final mataPertama = find.byIcon(Icons.visibility_outlined).first;
      await tester.tap(mataPertama);
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(2));
    });
  });

  group('Layar 27 (Ganti Password) Validasi Form', () {
    testWidgets('menampilkan error jika field kosong', (tester) async {
      final fakeRepo = FakeAuthRepository();
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      await tester.tap(find.text('Simpan Password Baru'));
      await tester.pump();

      expect(find.text('Password saat ini wajib diisi.'), findsOneWidget);
      expect(find.text('Password baru wajib diisi.'), findsOneWidget);
      expect(find.text('Ulangi password baru wajib diisi.'), findsOneWidget);
      expect(fakeRepo.passwordSaatIniDipanggil, isNull);
    });

    testWidgets('menampilkan error jika password baru kurang dari 6 karakter',
        (tester) async {
      final fakeRepo = FakeAuthRepository();
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'passwordLama123');
      await tester.enterText(textFields.at(1), '12345');
      await tester.enterText(textFields.at(2), '12345');

      await tester.tap(find.text('Simpan Password Baru'));
      await tester.pump();

      expect(find.text('Password baru minimal 6 karakter.'), findsOneWidget);
      expect(fakeRepo.passwordSaatIniDipanggil, isNull);
    });

    testWidgets('menampilkan error jika ulangi password baru tidak cocok',
        (tester) async {
      final fakeRepo = FakeAuthRepository();
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'passwordLama123');
      await tester.enterText(textFields.at(1), 'passwordBaru123');
      await tester.enterText(textFields.at(2), 'passwordBeda123');

      await tester.tap(find.text('Simpan Password Baru'));
      await tester.pump();

      expect(
        find.text('Ulangi password baru harus sama dengan password baru.'),
        findsOneWidget,
      );
      expect(fakeRepo.passwordSaatIniDipanggil, isNull);
    });
  });

  group('Layar 27 (Ganti Password) Error dari Repository & Sukses', () {
    testWidgets('menampilkan error jika password saat ini salah',
        (tester) async {
      final fakeRepo = FakeAuthRepository()..harusGagalSaatIni = true;
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'passwordSalah');
      await tester.enterText(textFields.at(1), 'passwordBaru123');
      await tester.enterText(textFields.at(2), 'passwordBaru123');

      await tester.tap(find.text('Simpan Password Baru'));
      await tester.pumpAndSettle();

      expect(find.text('Password saat ini salah.'), findsAtLeast(1));
    });

    testWidgets('menampilkan error jika password baru sama dengan password lama',
        (tester) async {
      final fakeRepo = FakeAuthRepository()..harusGagalSama = true;
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'passwordSama123');
      await tester.enterText(textFields.at(1), 'passwordSama123');
      await tester.enterText(textFields.at(2), 'passwordSama123');

      await tester.tap(find.text('Simpan Password Baru'));
      await tester.pumpAndSettle();

      expect(
        find.text('Password baru tidak boleh sama dengan password saat ini.'),
        findsAtLeast(1),
      );
    });

    testWidgets('menampilkan SnackBar sukses jika berhasil', (tester) async {
      final fakeRepo = FakeAuthRepository();
      await tester.pumpWidget(buildWidget(repo: fakeRepo));

      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'passwordLama123');
      await tester.enterText(textFields.at(1), 'passwordBaru123');
      await tester.enterText(textFields.at(2), 'passwordBaru123');

      await tester.tap(find.text('Simpan Password Baru'));
      await tester.pump();

      expect(fakeRepo.passwordSaatIniDipanggil, 'passwordLama123');
      expect(fakeRepo.passwordBaruDipanggil, 'passwordBaru123');
      expect(find.text('Password berhasil diperbarui.'), findsOneWidget);
    });
  });
}
