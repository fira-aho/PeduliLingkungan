import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/router/aturan_akses.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../core/widgets/tombol_utama.dart';
import '../../auth/data/auth_controller.dart';
import '../data/event_repository.dart';
import '../models/event_model.dart';
import '../widgets/event_card.dart';

/// Screen 5: Daftar Event (Cari & Filter)
///
/// Memungkinkan Anggota dan Pengurus/Admin mencari dan memfilter event
/// berdasarkan lokasi, kata kunci judul, status, dan tanggal pelaksanaan (FR-09).
class DaftarEventScreen extends StatefulWidget {
  final EventRepository? repository;

  const DaftarEventScreen({
    super.key,
    this.repository,
  });

  @override
  State<DaftarEventScreen> createState() => _DaftarEventScreenState();
}

class _DaftarEventScreenState extends State<DaftarEventScreen> {
  late final EventRepository _repository;
  final TextEditingController _searchController = TextEditingController();

  List<EventModel>? _events;
  bool _isLoading = true;
  String? _errorMessage;

  // Filter state
  JenisStatus? _selectedStatus;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? EventRepository();
    _loadEvents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AuthController>();
      final currentUserId = auth.profil?.id;

      final data = await _repository.getEvents(
        searchQuery: _searchController.text.trim(),
        filterTanggal: _selectedDate,
        filterStatus: _selectedStatus,
        currentUserId: currentUserId,
      );

      if (!mounted) return;
      setState(() {
        _events = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _pilihTanggal() async {
    final sekarang = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? sekarang,
      firstDate: DateTime(sekarang.year - 1),
      lastDate: DateTime(sekarang.year + 2),
      helpText: 'Pilih Tanggal Event',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.forest,
              onPrimary: AppColors.bone,
              surface: AppColors.bone,
              onSurface: AppColors.ink,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil != null) {
      setState(() {
        _selectedDate = hasil;
      });
      _loadEvents();
    }
  }

  void _resetFilter() {
    setState(() {
      _searchController.clear();
      _selectedStatus = null;
      _selectedDate = null;
    });
    _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final isPengurus = auth.isPengurus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Event'),
        actions: [
          if (_selectedStatus != null ||
              _selectedDate != null ||
              _searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_outlined),
              tooltip: 'Reset Filter',
              onPressed: _resetFilter,
            ),
        ],
      ),
      floatingActionButton: isPengurus
          ? FloatingActionButton.extended(
              onPressed: () async {
                final hasil = await context.push(Rute.buatEvent);
                if (hasil == true) {
                  _loadEvents();
                }
              },
              backgroundColor: AppColors.forest,
              foregroundColor: AppColors.bone,
              icon: const Icon(Icons.add),
              label: const Text('Buat Event'),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.forest,
        backgroundColor: AppColors.bone,
        onRefresh: _loadEvents,
        child: Column(
          children: [
            // Panel pencarian & filter
            Container(
              color: AppColors.cardTint.withValues(alpha: 0.5),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onSubmitted: (_) => _loadEvents(),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau lokasi event...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                _loadEvents();
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      filled: true,
                      fillColor: AppColors.bone,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.4),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.4),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                        borderSide: const BorderSide(
                          color: AppColors.forest,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Filter status dan tanggal
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Chip Tombol Tanggal
                        ActionChip(
                          avatar: Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: _selectedDate != null
                                ? AppColors.bone
                                : AppColors.forest,
                          ),
                          label: Text(
                            _selectedDate != null
                                ? DateFormat('d MMM yyyy', 'id_ID')
                                    .format(_selectedDate!)
                                : 'Pilih Tanggal',
                            style: AppTextStyles.labelStamp.copyWith(
                              color: _selectedDate != null
                                  ? AppColors.bone
                                  : AppColors.ink,
                            ),
                          ),
                          backgroundColor: _selectedDate != null
                              ? AppColors.forest
                              : AppColors.bone,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.statusTag),
                            side: BorderSide(
                              color: _selectedDate != null
                                  ? AppColors.forest
                                  : AppColors.border,
                            ),
                          ),
                          onPressed: _pilihTanggal,
                        ),
                        if (_selectedDate != null) ...[
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: 'Hapus filter tanggal',
                            onPressed: () {
                              setState(() {
                                _selectedDate = null;
                              });
                              _loadEvents();
                            },
                          ),
                        ],
                        const SizedBox(width: 8),

                        // Filter Chip: Semua
                        _buildStatusFilterChip(
                          label: 'Semua Status',
                          isSelected: _selectedStatus == null,
                          onSelected: () {
                            if (_selectedStatus != null) {
                              setState(() {
                                _selectedStatus = null;
                              });
                              _loadEvents();
                            }
                          },
                        ),
                        const SizedBox(width: 6),

                        // Filter Chip: Akan Datang
                        _buildStatusFilterChip(
                          label: 'Akan Datang',
                          isSelected:
                              _selectedStatus == JenisStatus.akanDatang,
                          onSelected: () {
                            setState(() {
                              _selectedStatus =
                                  _selectedStatus == JenisStatus.akanDatang
                                      ? null
                                      : JenisStatus.akanDatang;
                            });
                            _loadEvents();
                          },
                        ),
                        const SizedBox(width: 6),

                        // Filter Chip: Berlangsung
                        _buildStatusFilterChip(
                          label: 'Berlangsung',
                          isSelected:
                              _selectedStatus == JenisStatus.berlangsung,
                          onSelected: () {
                            setState(() {
                              _selectedStatus =
                                  _selectedStatus == JenisStatus.berlangsung
                                      ? null
                                      : JenisStatus.berlangsung;
                            });
                            _loadEvents();
                          },
                        ),
                        const SizedBox(width: 6),

                        // Filter Chip: Selesai
                        _buildStatusFilterChip(
                          label: 'Selesai',
                          isSelected: _selectedStatus == JenisStatus.selesai,
                          onSelected: () {
                            setState(() {
                              _selectedStatus =
                                  _selectedStatus == JenisStatus.selesai
                                      ? null
                                      : JenisStatus.selesai;
                            });
                            _loadEvents();
                          },
                        ),
                        const SizedBox(width: 6),

                        // Filter Chip: Dibatalkan
                        _buildStatusFilterChip(
                          label: 'Dibatalkan',
                          isSelected:
                              _selectedStatus == JenisStatus.dibatalkan,
                          onSelected: () {
                            setState(() {
                              _selectedStatus =
                                  _selectedStatus == JenisStatus.dibatalkan
                                      ? null
                                      : JenisStatus.dibatalkan;
                            });
                            _loadEvents();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Konten Utama (List Event / Loading / Error / Empty)
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: AppTextStyles.labelStamp.copyWith(
          color: isSelected ? AppColors.bone : AppColors.ink,
        ),
      ),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: AppColors.forest,
      backgroundColor: AppColors.bone,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.statusTag),
        side: BorderSide(
          color: isSelected ? AppColors.forest : AppColors.border,
        ),
      ),
      onSelected: (_) => onSelected(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.forest,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.brick,
              ),
              const SizedBox(height: 12),
              Text(
                'Gagal Memuat Event',
                style: AppTextStyles.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              TombolUtama(
                label: 'Coba Lagi',
                onPressed: _loadEvents,
              ),
            ],
          ),
        ),
      );
    }

    final events = _events ?? [];
    if (events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.event_busy_outlined,
                size: 64,
                color: AppColors.muted,
              ),
              const SizedBox(height: 16),
              Text(
                'Tidak Ada Event',
                style: AppTextStyles.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _searchController.text.isNotEmpty ||
                        _selectedStatus != null ||
                        _selectedDate != null
                    ? 'Tidak ada kegiatan yang sesuai dengan filter atau pencarianmu.'
                    : 'Belum ada kegiatan bersih-bersih yang dijadwalkan.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.muted,
                ),
              ),
              if (_searchController.text.isNotEmpty ||
                  _selectedStatus != null ||
                  _selectedDate != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _resetFilter,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Reset Filter'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final item = events[index];
        return EventCard(
          event: item,
          onTap: () async {
            await context.push(Rute.detailEvent(item.id));
            // Segarkan data bila ada perubahan RSVP atau status setelah kembali
            _loadEvents();
          },
        );
      },
    );
  }
}
