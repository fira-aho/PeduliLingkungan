import 'dart:async';
import 'package:flutter/material.dart';
import '../services/geocoding_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Input alamat dengan saran autocomplete otomatis (forward geocoding Nominatim).
///
/// Mengikuti sistem desain *Tanah & Daun* (`core/theme`). Hanya memicu pencarian saat
/// pengguna mengetik (>= 3 karakter dengan debounce 500 ms), bukan saat `controller`
/// diperbarui secara terprogram (misalnya dari pilihan titik di peta).
class InputAlamatOtomatis extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final String hintTeks;
  final String? errorTeks;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final IconData prefixIcon;
  final void Function(String alamat, double lat, double lng)? onAlamatDipilih;
  final ValueChanged<String>? onChanged;
  final Future<List<SaranAlamat>> Function(String query)? onCariAlamat;
  final Duration debounceDuration;

  const InputAlamatOtomatis({
    super.key,
    required this.controller,
    this.label = 'Lokasi',
    this.hintTeks = 'Ketik nama jalan, taman, atau titik kumpul...',
    this.errorTeks,
    this.validator,
    this.enabled = true,
    this.prefixIcon = Icons.location_on_outlined,
    this.onAlamatDipilih,
    this.onChanged,
    this.onCariAlamat,
    this.debounceDuration = const Duration(milliseconds: 500),
  });

  @override
  State<InputAlamatOtomatis> createState() => _InputAlamatOtomatisState();
}

class _InputAlamatOtomatisState extends State<InputAlamatOtomatis> {
  Timer? _debounceTimer;
  int _urutanPermintaan = 0;
  bool _sedangMemuat = false;
  bool _teksTidakKosong = false;
  List<SaranAlamat> _daftarSaran = const [];

  @override
  void initState() {
    super.initState();
    _teksTidakKosong = widget.controller.text.isNotEmpty;
    widget.controller.addListener(_sinkronIkonHapus);
  }

  @override
  void didUpdateWidget(covariant InputAlamatOtomatis oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_sinkronIkonHapus);
      _teksTidakKosong = widget.controller.text.isNotEmpty;
      widget.controller.addListener(_sinkronIkonHapus);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    widget.controller.removeListener(_sinkronIkonHapus);
    super.dispose();
  }

  void _sinkronIkonHapus() {
    final adaTeks = widget.controller.text.isNotEmpty;
    if (adaTeks != _teksTidakKosong && mounted) {
      setState(() => _teksTidakKosong = adaTeks);
    }
  }

  void _tanganiKetikanPengguna(String value) {
    widget.onChanged?.call(value);

    _debounceTimer?.cancel();
    _urutanPermintaan++;

    final query = value.trim();
    if (query.length < 3) {
      if (_sedangMemuat || _daftarSaran.isNotEmpty) {
        setState(() {
          _sedangMemuat = false;
          _daftarSaran = const [];
        });
      }
      return;
    }

    _debounceTimer = Timer(widget.debounceDuration, () {
      _jalankanPencarian(query);
    });
  }

  Future<void> _jalankanPencarian(String query) async {
    final seq = ++_urutanPermintaan;
    if (mounted) {
      setState(() => _sedangMemuat = true);
    }

    final cariFn = widget.onCariAlamat ?? GeocodingService.cariAlamat;
    final hasil = await cariFn(query);

    if (!mounted || seq != _urutanPermintaan) return;
    setState(() {
      _sedangMemuat = false;
      _daftarSaran = hasil.take(5).toList();
    });
  }

  void _pilihSaran(SaranAlamat saran) {
    _debounceTimer?.cancel();
    _urutanPermintaan++;

    widget.controller.value = TextEditingValue(
      text: saran.alamat,
      selection: TextSelection.collapsed(offset: saran.alamat.length),
    );

    setState(() {
      _sedangMemuat = false;
      _daftarSaran = const [];
    });

    FocusScope.of(context).unfocus();
    widget.onAlamatDipilih?.call(saran.alamat, saran.lat, saran.lng);
  }

  void _bersihkanTeks() {
    _debounceTimer?.cancel();
    _urutanPermintaan++;
    widget.controller.clear();
    setState(() {
      _sedangMemuat = false;
      _daftarSaran = const [];
      _teksTidakKosong = false;
    });
    widget.onChanged?.call('');
  }

  Widget? _buildSuffix() {
    if (!_sedangMemuat && !(_teksTidakKosong && widget.enabled)) {
      return null;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_sedangMemuat)
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.forest,
              ),
            ),
          ),
        if (_teksTidakKosong && widget.enabled)
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
            tooltip: 'Hapus teks lokasi',
            onPressed: _bersihkanTeks,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null && label.isNotEmpty) ...[
          Text(label, style: AppTextStyles.labelLarge),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          validator: widget.validator,
          onChanged: _tanganiKetikanPengguna,
          textInputAction: TextInputAction.next,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: widget.hintTeks,
            errorText: widget.errorTeks,
            prefixIcon: Icon(widget.prefixIcon, color: AppColors.forest),
            suffixIcon: _buildSuffix(),
          ),
        ),
        if (_daftarSaran.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            decoration: BoxDecoration(
              color: AppColors.fieldWhite,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.65),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: _daftarSaran.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                color: AppColors.border.withValues(alpha: 0.25),
              ),
              itemBuilder: (context, index) {
                final saran = _daftarSaran[index];
                return InkWell(
                  onTap: () => _pilihSaran(saran),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.place_outlined,
                            size: 18,
                            color: AppColors.forest,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            saran.alamat,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14,
                              color: AppColors.ink,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
