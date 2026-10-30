import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_tag.dart';

/// Status usulan event: menunggu, disetujui, atau ditolak.
enum StatusUsulan {
  menunggu,
  disetujui,
  ditolak;

  String get label {
    switch (this) {
      case StatusUsulan.menunggu:
        return 'Menunggu';
      case StatusUsulan.disetujui:
        return 'Disetujui';
      case StatusUsulan.ditolak:
        return 'Ditolak';
    }
  }

  Color get warnaBadge {
    switch (this) {
      case StatusUsulan.menunggu:
        return AppColors.terracotta;
      case StatusUsulan.disetujui:
        return AppColors.forest;
      case StatusUsulan.ditolak:
        return AppColors.brick;
    }
  }

  JenisStatus get jenisStatus {
    switch (this) {
      case StatusUsulan.menunggu:
        return JenisStatus.menunggu;
      case StatusUsulan.disetujui:
        return JenisStatus.disetujui;
      case StatusUsulan.ditolak:
        return JenisStatus.ditolak;
    }
  }

  static StatusUsulan fromString(String? value) {
    if (value == null) return StatusUsulan.menunggu;
    switch (value.trim().toLowerCase()) {
      case 'disetujui':
        return StatusUsulan.disetujui;
      case 'ditolak':
        return StatusUsulan.ditolak;
      case 'menunggu':
      default:
        return StatusUsulan.menunggu;
    }
  }
}
