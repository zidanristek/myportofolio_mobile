import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Daftar experience dari `GET /api/v1/experiences/`.
class ExperienceListPage extends StatefulWidget {
  const ExperienceListPage({super.key});

  @override
  State<ExperienceListPage> createState() => _ExperienceListPageState();
}

class _ExperienceListPageState extends State<ExperienceListPage> {
  // Future dibuat sekali di initState, bukan di build, supaya rebuild
  // tidak mengirim request baru.
  late Future<List<Experience>> _experiences;

  @override
  void initState() {
    super.initState();
    _experiences = _fetch();
  }

  Future<List<Experience>> _fetch() =>
      context.read<ApiClient>().getExperiences();

  Future<void> _reload() {
    final future = _fetch();
    setState(() {
      _experiences = future;
    });
    return future.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah Experience',
        backgroundColor: const Color(0xFF0E7B45),
        foregroundColor: Colors.white,
        onPressed: () async {
          final saved = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (context) => const ExperienceFormPage()),
          );
          if (saved ?? false) _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Experience>>(
          future: _experiences,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _Message(
                icon: Icons.cloud_off,
                text: error is ApiException
                    ? 'Gagal memuat experience (${error.statusCode}).'
                    : 'Tidak bisa terhubung ke server.',
                action: FilledButton.icon(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              );
            }
            final experiences = snapshot.data!;
            if (experiences.isEmpty) {
              return const _Message(
                icon: Icons.work_off_outlined,
                text: 'Belum ada experience.',
              );
            }
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8.0),
              itemCount: experiences.length,
              itemBuilder: (context, index) =>
                  _ExperienceTile(experience: experiences[index]),
            );
          },
        ),
      ),
    );
  }
}

class _ExperienceTile extends StatelessWidget {
  const _ExperienceTile({required this.experience});

  final Experience experience;

  @override
  Widget build(BuildContext context) {
    final thumbnail = thumbnailUrlOf(experience);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF00A551),
          foregroundImage: thumbnail == null ? null : NetworkImage(thumbnail),
          child: const Icon(Icons.work, color: Colors.white),
        ),
        title: Text(experience.title),
        subtitle: Text(
          '${experience.categoryDisplay} · ${periodOf(experience)}\n'
          '${experience.description}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: Text('★ ${experience.starCount}'),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExperienceDetailPage(experience: experience),
          ),
        ),
      ),
    );
  }
}

/// Pesan kosong atau error yang tetap bisa ditarik untuk refresh.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32.0),
      children: [
        const SizedBox(height: 80),
        Icon(icon, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center),
        if (action != null) ...[
          const SizedBox(height: 16),
          Center(child: action),
        ],
      ],
    );
  }
}
