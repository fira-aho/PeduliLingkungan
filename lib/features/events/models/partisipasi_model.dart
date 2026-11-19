/// Model data partisipasi (RSVP event) dari tabel `public.partisipasi`.
class PartisipasiModel {
  final String id;
  final String eventId;
  final String userId;
  final DateTime dibuatPada;
  final String? namaUser;
  final String? roleUser;

  const PartisipasiModel({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.dibuatPada,
    this.namaUser,
    this.roleUser,
  });

  factory PartisipasiModel.fromJson(Map<String, dynamic> json) {
    String? nama;
    String? role;

    if (json['profiles'] is Map) {
      nama = json['profiles']['nama_lengkap'] as String?;
      role = json['profiles']['role'] as String?;
    }

    return PartisipasiModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      userId: json['user_id'] as String,
      dibuatPada: json['dibuat_pada'] != null
          ? DateTime.parse(json['dibuat_pada'] as String)
          : DateTime.now(),
      namaUser: nama,
      roleUser: role,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_id': eventId,
      'user_id': userId,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }
}
