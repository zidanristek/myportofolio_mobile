import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

/// URL gambar thumbnail; path `/static/...` dari server ditempel ke
/// [apiBaseUrl]. `null` kalau experience tidak punya thumbnail.
String? thumbnailUrlOf(Experience experience) {
  final url = experience.thumbnailUrl;
  if (url.isEmpty) return null;
  return url.startsWith('http') ? url : '$apiBaseUrl$url';
}

/// Periode experience, misalnya `01/09/2026 - Sekarang`.
String periodOf(Experience experience) {
  final start = experience.startedAt;
  final end = experience.endedAt;
  final from = start == null ? '-' : formatDate(start.toLocal());
  final to = experience.isOngoing || end == null
      ? 'Sekarang'
      : formatDate(end.toLocal());
  return '$from - $to';
}

/// Semua field satu experience yang dikirim API.
class ExperienceDetailPage extends StatelessWidget {
  const ExperienceDetailPage({super.key, required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final thumbnail = thumbnailUrlOf(experience);
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Experience'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          if (thumbnail != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.network(
                thumbnail,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            experience.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(experience.categoryDisplay)),
              Chip(
                label: Text(
                  experience.isOngoing ? 'Masih berjalan' : 'Selesai',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.date_range),
            title: const Text('Periode'),
            subtitle: Text(periodOf(experience)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star, color: Colors.amber),
            title: Text('${experience.starCount} bintang'),
            subtitle: experience.starredByNames.isEmpty
                ? null
                : Text(experience.starredByNames),
          ),
          const Divider(),
          Text(experience.description, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
