import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Modal dialog/sheet untuk menolak usulan event dengan alasan wajib (FR-06, Frame F4).
class DialogTolakUsulan extends StatefulWidget {
  final String judulUsulan;

  const DialogTolakUsulan({
    super.key,
    required this.judulUsulan,
  });

  /// Helper statis untuk menampilkan dialog
  static Future<String?> show(BuildContext context, {required String judulUsulan}) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => DialogTolakUsulan(judulUsulan: judulUsulan),
    );
  }

  @override
  State<DialogTolakUsulan> createState() => _DialogTolakUsulanState();
}

class _DialogTolakUsulanState extends State<DialogTolakUsulan> {
  final _alasanController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _alasanController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, _alasanController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 0.5),
      ),
      backgroundColor: AppColors.cardTint,
      title: Row(
        children: [
          const Icon(Icons.cancel_outlined, color: AppColors.brick, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tolak Usulan Ini?',
              style: AppTextStyles.titleMedium.copyWith(color: AppColors.brick),
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Usulan: "${widget.judulUsulan}"',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Pengaju akan menerima notifikasi beserta alasan penolakan yang Anda tuliskan.',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _alasanController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Alasan Penolakan (Wajib)*',
                  hintText: 'Contoh: Lokasi tersebut sudah diagendakan oleh dinas kebersihan minggu depan...',
                  alignLabelWithHint: true,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Alasan penolakan wajib diisi.';
                  }
                  if (val.trim().length < 5) {
                    return 'Alasan penolakan minimal 5 karakter.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Batal', style: TextStyle(color: AppColors.muted)),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.brick,
            foregroundColor: AppColors.bone,
          ),
          child: const Text('Tolak Usulan'),
        ),
      ],
    );
  }
}
