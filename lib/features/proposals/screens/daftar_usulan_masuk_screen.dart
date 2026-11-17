import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../data/usulan_controller.dart';
import '../models/status_usulan.dart';
import '../widgets/usulan_card.dart';
import 'detail_usulan_screen.dart';
import 'form_ajukan_usulan_screen.dart';

/// Screen 9: Daftar Usulan Masuk (Akses: Pengurus — FR-05, Frame 9, F10a kosong).
class DaftarUsulanMasukScreen extends StatefulWidget {
  const DaftarUsulanMasukScreen({super.key});

  @override
  State<DaftarUsulanMasukScreen> createState() =>
      _DaftarUsulanMasukScreenState();
}

class _DaftarUsulanMasukScreenState extends State<DaftarUsulanMasukScreen> {
  StatusUsulan? _filterDipilih;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsulanController>().muatDaftarUsulanMasuk(
        status: _filterDipilih,
      );
    });
  }

  void _ubahFilter(StatusUsulan? status) {
    setState(() {
      _filterDipilih = status;
    });
    context.read<UsulanController>().muatDaftarUsulanMasuk(status: status);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UsulanController>();

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.bone,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Text(
          'Usulan Masuk',
          style: AppTextStyles.headlineMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan',
            icon: const Icon(Icons.refresh, color: AppColors.forest),
            onPressed: () =>
                controller.muatDaftarUsulanMasuk(status: _filterDipilih),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.border.withValues(alpha: 0.3),
            height: 1,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          _buildFilterBar(),

          // Konten Utama
          Expanded(
            child: RefreshIndicator(
              color: AppColors.forest,
              onRefresh: () =>
                  controller.muatDaftarUsulanMasuk(status: _filterDipilih),
              child: _buildBody(controller),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final hasil = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const FormAjukanUsulanScreen()),
          );
          if (hasil == true && mounted) {
            controller.muatDaftarUsulanMasuk(status: _filterDipilih);
          }
        },
        backgroundColor: AppColors.terracotta,
        foregroundColor: AppColors.bone,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        icon: const Icon(Icons.add),
        label: Text(
          'Ajukan Usulan',
          style: AppTextStyles.buttonPrimary,
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      color: AppColors.bone,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(label: 'Semua', status: null),
            const SizedBox(width: 8),
            _buildFilterChip(label: 'Menunggu', status: StatusUsulan.menunggu),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Disetujui',
              status: StatusUsulan.disetujui,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(label: 'Ditolak', status: StatusUsulan.ditolak),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required StatusUsulan? status,
  }) {
    final isSelected = _filterDipilih == status;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => _ubahFilter(status),
      selectedColor: AppColors.forest,
      backgroundColor: AppColors.cardTint,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.bone : AppColors.ink,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 14,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.forest : AppColors.border.withValues(alpha: 0.5),
        width: 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
    );
  }

  Widget _buildBody(UsulanController controller) {
    if (controller.isLoading && controller.daftarUsulanMasuk.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.forest),
      );
    }

    if (controller.errorMessage != null &&
        controller.daftarUsulanMasuk.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.brick),
              const SizedBox(height: 12),
              Text(
                'Terjadi Masalah',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.brick,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                controller.errorMessage!,
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    controller.muatDaftarUsulanMasuk(status: _filterDipilih),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (controller.daftarUsulanMasuk.isEmpty) {
      // Empty state (Frame F10a)
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardTint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: const Icon(
                      Icons.inbox_outlined,
                      size: 56,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Belum Ada Usulan Masuk',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _filterDipilih != null
                        ? 'Tidak ada usulan dengan status ${_filterDipilih!.label.toLowerCase()}.'
                        : 'Usulan kegiatan bersih-bersih dari warga atau anggota akan tampil di sini untuk ditinjau.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.muted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: controller.daftarUsulanMasuk.length,
      itemBuilder: (context, index) {
        final usulan = controller.daftarUsulanMasuk[index];
        return UsulanCard(
          usulan: usulan,
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailUsulanScreen(usulanId: usulan.id),
              ),
            );
            // Segarkan data setelah kembali dari detail jika ada perubahan
            if (mounted) {
              controller.muatDaftarUsulanMasuk(status: _filterDipilih);
            }
          },
        );
      },
    );
  }
}
