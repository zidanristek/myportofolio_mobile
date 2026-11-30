import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Satu entri experience, sama dengan `ExperienceSerializer` di Django.
///
/// Field yang diisi server (id, tanggal, hitungan bintang, URL thumbnail)
/// hanya dibaca dari JSON dan tidak pernah ikut dikirim saat `POST`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  Experience({
    this.id,
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.categoryDisplay = '',
    this.thumbnail = '',
    this.thumbnailUrl = '',
    this.position = 0,
    this.startedAt,
    this.endedAt,
    this.isOngoing = true,
    this.isFinished = false,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;

  /// Kunci pilihan di web, misalnya `part-time`.
  final String category;

  @JsonKey(includeToJson: false)
  final String categoryDisplay;

  /// Path static atau URL penuh; boleh kosong.
  @JsonKey(defaultValue: '')
  final String thumbnail;

  /// Path yang siap dipakai, sudah ditambah `/static/` oleh server.
  @JsonKey(includeToJson: false, defaultValue: '')
  final String thumbnailUrl;

  final int position;

  @JsonKey(includeToJson: false)
  final DateTime? startedAt;

  @JsonKey(includeToJson: false)
  final DateTime? endedAt;

  @JsonKey(includeToJson: false)
  final bool isOngoing;

  /// Hanya dikirim: server mengubahnya menjadi `ended_at` saat menyimpan.
  @JsonKey(includeFromJson: false, includeToJson: true)
  final bool isFinished;

  @JsonKey(includeToJson: false)
  final int starCount;

  @JsonKey(includeToJson: false)
  final bool isStarred;

  /// Nama pemberi bintang, dipisah koma oleh server.
  @JsonKey(includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
