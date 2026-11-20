import 'package:flutter_test/flutter_test.dart';
import 'package:pedulilingkungan/core/widgets/rencana_biaya.dart';

void main() {
  group('RencanaBiayaData Tests', () {
    test('menghitung total otomatis dari ketiga komponen biaya', () {
      const data = RencanaBiayaData(
        peralatan: 250000,
        konsumsi: 150000,
        lainnya: 50000,
      );

      expect(data.total, equals(450000));
    });

    test('formatRupiah memformat nominal dengan benar', () {
      expect(RencanaBiayaData.formatRupiah(0), equals('Rp 0'));
      expect(RencanaBiayaData.formatRupiah(50000), equals('Rp 50.000'));
      expect(RencanaBiayaData.formatRupiah(1250000), equals('Rp 1.250.000'));
      expect(RencanaBiayaData.formatRupiah(-25000), equals('-Rp 25.000'));
    });

    test('SumberDana enum mapping dari kode', () {
      expect(SumberDana.fromKode('kas_komunitas'), equals(SumberDana.kasKomunitas));
      expect(SumberDana.fromKode('sponsor'), equals(SumberDana.sponsor));
      expect(SumberDana.fromKode('donasi'), equals(SumberDana.donasi));
      expect(SumberDana.fromKode('swadaya'), equals(SumberDana.swadaya));
      expect(SumberDana.fromKode('tidak_ada'), isNull);
    });

    test('copyWith memperbarui nilai dengan benar', () {
      const awal = RencanaBiayaData(peralatan: 100000, konsumsi: 50000);
      final update = awal.copyWith(konsumsi: 75000, sumberDana: SumberDana.kasKomunitas);

      expect(update.peralatan, equals(100000));
      expect(update.konsumsi, equals(75000));
      expect(update.sumberDana, equals(SumberDana.kasKomunitas));
      expect(update.total, equals(175000));
    });
  });
}
