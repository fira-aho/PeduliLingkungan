import 'package:intl/intl.dart';
import '../../../core/widgets/rencana_biaya.dart';
import 'date_helper.dart';
import 'status_usulan.dart';

/// Model representasi data dari tabel `public.usulan_event`.
class UsulanEvent {
  final String id;
  final String pengajuId;
  final String? pengajuNama;
  final String judul;
  final String lokasiTeks;
  final double? lat;
  final double? lng;
  final DateTime tanggalDiusulkan;
  final String alasan;
  final String proposalPath;
  final String proposalNamaFile;
  final int biayaPeralatan;
  final int biayaKonsumsi;
  final int biayaLainnya;
  final SumberDana sumberDana;
  final StatusUsulan status;
  final String? alasanPenolakan;
  final String? catatanPersetujuan;
  final String? ditinjauOleh;
  final String? ditinjauNama;
  final DateTime? ditinjauPada;
  final DateTime dibuatPada;

  const UsulanEvent({
    required this.id,
    required this.pengajuId,
    this.pengajuNama,
    required this.judul,
    required this.lokasiTeks,
    this.lat,
    this.lng,
    required this.tanggalDiusulkan,
    required this.alasan,
    required this.proposalPath,
    required this.proposalNamaFile,
    this.biayaPeralatan = 0,
    this.biayaKonsumsi = 0,
    this.biayaLainnya = 0,
    this.sumberDana = SumberDana.kasKomunitas,
    this.status = StatusUsulan.menunggu,
    this.alasanPenolakan,
    this.catatanPersetujuan,
    this.ditinjauOleh,
    this.ditinjauNama,
    this.ditinjauPada,
    required this.dibuatPada,
  });

  /// Total dari ketiga kategori biaya
  int get totalBiaya => biayaPeralatan + biayaKonsumsi + biayaLainnya;

  /// Format rupiah untuk total biaya
  String get totalBiayaFormat => _formatRupiah(totalBiaya);

  /// Format rupiah untuk biaya peralatan
  String get biayaPeralatanFormat => _formatRupiah(biayaPeralatan);

  /// Format rupiah untuk biaya konsumsi
  String get biayaKonsumsiFormat => _formatRupiah(biayaKonsumsi);

  /// Format rupiah untuk biaya lainnya
  String get biayaLainnyaFormat => _formatRupiah(biayaLainnya);

  /// Format tanggal Indonesia (contoh: "14 November 2026")
  String get tanggalDiusulkanFormat => DateHelper.formatLengkap(tanggalDiusulkan);

  /// Format tanggal singkat (contoh: "14 Nov 2026")
  String get tanggalDiusulkanSingkat => DateHelper.formatSingkat(tanggalDiusulkan);

  /// Helper internal untuk format mata uang Rupiah
  static String _formatRupiah(int nominal) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatCurrency.format(nominal);
  }

  factory UsulanEvent.fromJson(Map<String, dynamic> json) {
    // Parser untuk tanggal
    DateTime parseDate(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
      return DateTime.now();
    }

    DateTime? parseNullableDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    // Ambil nama profil jika hasil query menyertakan join
    String? pengajuNama;
    if (json['pengaju'] is Map<String, dynamic>) {
      pengajuNama = json['pengaju']['nama_lengkap'] as String?;
    }

    String? ditinjauNama;
    if (json['peninjau'] is Map<String, dynamic>) {
      ditinjauNama = json['peninjau']['nama_lengkap'] as String?;
    }

    return UsulanEvent(
      id: json['id'] as String,
      pengajuId: json['pengaju_id'] as String,
      pengajuNama: pengajuNama,
      judul: (json['judul'] as String?) ?? '',
      lokasiTeks: (json['lokasi_teks'] as String?) ?? '',
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      tanggalDiusulkan: parseDate(json['tanggal_diusulkan']),
      alasan: (json['alasan'] as String?) ?? '',
      proposalPath: (json['proposal_path'] as String?) ?? '',
      proposalNamaFile: (json['proposal_nama_file'] as String?) ?? 'Proposal.pdf',
      biayaPeralatan: (json['biaya_peralatan'] as num?)?.toInt() ?? 0,
      biayaKonsumsi: (json['biaya_konsumsi'] as num?)?.toInt() ?? 0,
      biayaLainnya: (json['biaya_lainnya'] as num?)?.toInt() ?? 0,
      sumberDana: SumberDana.fromKode(json['sumber_dana'] as String?) ?? SumberDana.kasKomunitas,
      status: StatusUsulan.fromString(json['status'] as String?),
      alasanPenolakan: json['alasan_penolakan'] as String?,
      catatanPersetujuan: json['catatan_persetujuan'] as String?,
      ditinjauOleh: json['ditinjau_oleh'] as String?,
      ditinjauNama: ditinjauNama,
      ditinjauPada: parseNullableDate(json['ditinjau_pada']),
      dibuatPada: parseDate(json['dibuat_pada']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pengaju_id': pengajuId,
      'judul': judul,
      'lokasi_teks': lokasiTeks,
      'lat': lat,
      'lng': lng,
      'tanggal_diusulkan': DateFormat('yyyy-MM-dd').format(tanggalDiusulkan),
      'alasan': alasan,
      'proposal_path': proposalPath,
      'proposal_nama_file': proposalNamaFile,
      'biaya_peralatan': biayaPeralatan,
      'biaya_konsumsi': biayaKonsumsi,
      'biaya_lainnya': biayaLainnya,
      'sumber_dana': sumberDana.kode,
      'status': status.name,
      'alasan_penolakan': alasanPenolakan,
      'catatan_persetujuan': catatanPersetujuan,
      'ditinjau_oleh': ditinjauOleh,
      'ditinjau_pada': ditinjauPada?.toIso8601String(),
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }

  UsulanEvent copyWith({
    String? id,
    String? pengajuId,
    String? pengajuNama,
    String? judul,
    String? lokasiTeks,
    double? lat,
    double? lng,
    DateTime? tanggalDiusulkan,
    String? alasan,
    String? proposalPath,
    String? proposalNamaFile,
    int? biayaPeralatan,
    int? biayaKonsumsi,
    int? biayaLainnya,
    SumberDana? sumberDana,
    StatusUsulan? status,
    String? alasanPenolakan,
    String? catatanPersetujuan,
    String? ditinjauOleh,
    String? ditinjauNama,
    DateTime? ditinjauPada,
    DateTime? dibuatPada,
  }) {
    return UsulanEvent(
      id: id ?? this.id,
      pengajuId: pengajuId ?? this.pengajuId,
      pengajuNama: pengajuNama ?? this.pengajuNama,
      judul: judul ?? this.judul,
      lokasiTeks: lokasiTeks ?? this.lokasiTeks,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      tanggalDiusulkan: tanggalDiusulkan ?? this.tanggalDiusulkan,
      alasan: alasan ?? this.alasan,
      proposalPath: proposalPath ?? this.proposalPath,
      proposalNamaFile: proposalNamaFile ?? this.proposalNamaFile,
      biayaPeralatan: biayaPeralatan ?? this.biayaPeralatan,
      biayaKonsumsi: biayaKonsumsi ?? this.biayaKonsumsi,
      biayaLainnya: biayaLainnya ?? this.biayaLainnya,
      sumberDana: sumberDana ?? this.sumberDana,
      status: status ?? this.status,
      alasanPenolakan: alasanPenolakan ?? this.alasanPenolakan,
      catatanPersetujuan: catatanPersetujuan ?? this.catatanPersetujuan,
      ditinjauOleh: ditinjauOleh ?? this.ditinjauOleh,
      ditinjauNama: ditinjauNama ?? this.ditinjauNama,
      ditinjauPada: ditinjauPada ?? this.ditinjauPada,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }
}
