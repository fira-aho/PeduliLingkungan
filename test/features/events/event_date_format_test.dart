import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:pedulilingkungan/features/events/models/event_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('Format Tanggal Indonesia (Fitur Event & Screen 8)', () {
    test('DateFormat intl dengan locale id_ID berhasil tanpa LocaleDataException', () {
      final date = DateTime(2026, 11, 15);
      final hasil = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
      expect(hasil, equals('Minggu, 15 November 2026'));
    });

    test('EventModel.formatTanggalIndonesia menghasilkan hari, tanggal, bulan, tahun', () {
      final date = DateTime(2026, 10, 28);
      final hasil = EventModel.formatTanggalIndonesia(date);
      expect(hasil, equals('Rabu, 28 Oktober 2026'));
    });

    test('EventModel.formatTanggalSingkat menghasilkan format d MMM yyyy', () {
      final date = DateTime(2026, 10, 28);
      final hasil = EventModel.formatTanggalSingkat(date);
      expect(hasil, equals('28 Okt 2026'));
    });
  });
}

