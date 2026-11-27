import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/status_usulan.dart';
import '../../../core/widgets/rencana_biaya.dart';
import '../models/usulan_event.dart';
import 'usulan_repository.dart';

/// Controller state management untuk fitur Usulan Event.
class UsulanController extends ChangeNotifier {
  final UsulanRepository _repository;

  UsulanController({UsulanRepository? repository})
      : _repository = repository ?? UsulanRepository();

  List<UsulanEvent> _daftarUsulanMasuk = [];
  List<UsulanEvent> _daftarUsulanSaya = [];
  UsulanEvent? _selectedUsulan;
  StatusUsulan? _filterStatus;
  bool _isLoading = false;
  String? _errorMessage;

  List<UsulanEvent> get daftarUsulanMasuk => _daftarUsulanMasuk;
  List<UsulanEvent> get daftarUsulanSaya => _daftarUsulanSaya;
  UsulanEvent? get selectedUsulan => _selectedUsulan;
  StatusUsulan? get filterStatus => _filterStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void bersihkanError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Memuat daftar usulan masuk untuk pengurus dengan opsi filter status.
  Future<void> muatDaftarUsulanMasuk({StatusUsulan? status}) async {
    _isLoading = true;
    _errorMessage = null;
    _filterStatus = status;
    notifyListeners();

    try {
      _daftarUsulanMasuk = await _repository.ambilDaftarUsulanMasuk(filterStatus: status);
    } catch (e) {
      _errorMessage = 'Gagal memuat usulan masuk: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat daftar usulan milik user anggota yang sedang login.
  Future<void> muatUsulanSaya() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _daftarUsulanSaya = await _repository.ambilUsulanSaya();
    } catch (e) {
      _errorMessage = 'Gagal memuat usulan saya: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat detail satu usulan berdasarkan ID.
  Future<void> muatDetailUsulan(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedUsulan = await _repository.ambilDetailUsulan(id);
    } catch (e) {
      _errorMessage = 'Gagal memuat detail usulan: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengajukan usulan event baru beserta upload file proposal PDF.
  Future<bool> ajukanUsulan({
    required String judul,
    required String lokasiTeks,
    double? lat,
    double? lng,
    required DateTime tanggalDiusulkan,
    required String alasan,
    required Uint8List proposalBytes,
    required String proposalNamaFile,
    required int biayaPeralatan,
    required int biayaKonsumsi,
    required int biayaLainnya,
    required SumberDana sumberDana,
    required String userId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Unggah file proposal ke bucket storage
      final proposalPath = await _repository.unggahProposal(
        userId: userId,
        bytes: proposalBytes,
        namaFile: proposalNamaFile,
      );

      // 2. Simpan record usulan ke database
      final usulanBaru = await _repository.ajukanUsulan(
        judul: judul,
        lokasiTeks: lokasiTeks,
        lat: lat,
        lng: lng,
        tanggalDiusulkan: tanggalDiusulkan,
        alasan: alasan,
        proposalPath: proposalPath,
        proposalNamaFile: proposalNamaFile,
        biayaPeralatan: biayaPeralatan,
        biayaKonsumsi: biayaKonsumsi,
        biayaLainnya: biayaLainnya,
        sumberDana: sumberDana,
      );

      _daftarUsulanSaya.insert(0, usulanBaru);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menolak usulan event (Pengurus).
  Future<bool> tolakUsulan({
    required String usulanId,
    required String alasan,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.tolakUsulan(
        usulanId: usulanId,
        alasan: alasan,
      );

      // Refresh data lokal jika ada
      if (_selectedUsulan != null && _selectedUsulan!.id == usulanId) {
        _selectedUsulan = _selectedUsulan!.copyWith(
          status: StatusUsulan.ditolak,
          alasanPenolakan: alasan,
          ditinjauPada: DateTime.now(),
        );
      }

      final index = _daftarUsulanMasuk.indexWhere((u) => u.id == usulanId);
      if (index != -1) {
        _daftarUsulanMasuk[index] = _daftarUsulanMasuk[index].copyWith(
          status: StatusUsulan.ditolak,
          alasanPenolakan: alasan,
          ditinjauPada: DateTime.now(),
        );
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Menyetujui usulan event lewat formulir persetujuan (Pengurus/Admin).
  Future<String?> setujuiUsulan({
    required String usulanId,
    required DateTime tanggal,
    required String jamMulai,
    required String jamSelesai,
    int? kuota,
    String? perlengkapan,
    required int biayaPeralatan,
    required int biayaKonsumsi,
    required int biayaLainnya,
    required SumberDana sumberDana,
    String? catatan,
    required String ketuaId,
    required String sekretarisId,
    required String bendaharaId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final eventId = await _repository.setujuiUsulan(
        usulanId: usulanId,
        tanggal: tanggal,
        jamMulai: jamMulai,
        jamSelesai: jamSelesai,
        kuota: kuota,
        perlengkapan: perlengkapan,
        biayaPeralatan: biayaPeralatan,
        biayaKonsumsi: biayaKonsumsi,
        biayaLainnya: biayaLainnya,
        sumberDana: sumberDana,
        catatan: catatan,
        ketuaId: ketuaId,
        sekretarisId: sekretarisId,
        bendaharaId: bendaharaId,
      );

      if (_selectedUsulan != null && _selectedUsulan!.id == usulanId) {
        _selectedUsulan = _selectedUsulan!.copyWith(
          status: StatusUsulan.disetujui,
          catatanPersetujuan: catatan,
          ditinjauPada: DateTime.now(),
        );
      }

      final index = _daftarUsulanMasuk.indexWhere((u) => u.id == usulanId);
      if (index != -1) {
        _daftarUsulanMasuk[index] = _daftarUsulanMasuk[index].copyWith(
          status: StatusUsulan.disetujui,
          catatanPersetujuan: catatan,
          ditinjauPada: DateTime.now(),
        );
      }

      return eventId;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mendapatkan signed url untuk melihat file proposal PDF
  Future<String?> ambilUrlProposal(String path) async {
    try {
      return await _repository.dapatkanUrlSignedProposal(path);
    } catch (e) {
      _errorMessage = 'Gagal mendapatkan tautan dokumen: $e';
      notifyListeners();
      return null;
    }
  }
}
