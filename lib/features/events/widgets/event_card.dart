import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/date_stamp.dart';
import '../../../core/widgets/status_tag.dart';
import '../models/event_model.dart';

/// Kartu tampilan ringkasan event untuk Daftar Event dan Beranda.
class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback onTap;

  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.bone,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris atas: DateStamp & StatusTag (+ penanda Terdaftar jika ada)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DateStamp(tanggal: event.tanggal, besar: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusTag(jenis: event.status),
                              const Spacer(),
                              if (event.isUserTerdaftar)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardTint,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.statusTag,
                                    ),
                                    border: Border.all(
                                      color:
                                          AppColors.forest.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.check,
                                        size: 12,
                                        color: AppColors.forest,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        'Terdaftar',
                                        style: AppTextStyles.labelStamp.copyWith(
                                          color: AppColors.forest,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            event.judul,
                            style: AppTextStyles.headlineSmall.copyWith(
                              fontSize: 17,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Lokasi
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.forest,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        event.lokasiTeks,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Garis pembatas tipis
                Container(
                  height: 1,
                  color: AppColors.border.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 8),

                // Informasi jam dan peserta
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 15,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          event.rentangJam,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.group_outlined,
                          size: 15,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          event.teksPeserta,
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
