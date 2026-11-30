import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/experience.dart';

void main() {
  final json = {
    'id': 'b0fc1cfe-1427-4584-a781-eafb7c47cbb3',
    'title': 'Fund Winner RISTEK Hackathon 2026',
    'description': 'Biotopia memenangi RISTEK Hackathon 2026.',
    'category': 'research',
    'category_display': 'Research',
    'thumbnail': 'img/experience/ristek-hackathon.jpg',
    'thumbnail_url': '/static/img/experience/ristek-hackathon.jpg',
    'position': 1,
    'started_at': '2026-02-14T00:00:00Z',
    'ended_at': '2026-02-16T00:00:00Z',
    'is_ongoing': false,
    'star_count': 1,
    'is_starred': false,
    'starred_by_names': 'zydan25',
  };

  test('fromJson reads snake_case fields from the DRF response', () {
    final e = Experience.fromJson(json);
    expect(e.id, json['id']);
    expect(e.categoryDisplay, 'Research');
    expect(e.thumbnailUrl, '/static/img/experience/ristek-hackathon.jpg');
    expect(e.startedAt, DateTime.utc(2026, 2, 14));
    expect(e.isOngoing, isFalse);
    expect(e.starCount, 1);
  });

  test('toJson sends only writable fields', () {
    final body = Experience(
      title: 'Asisten Dosen PBP',
      description: 'Membantu lab Flutter.',
      category: 'part-time',
      isFinished: true,
    ).toJson();
    expect(body.keys.toSet(), {
      'title',
      'description',
      'category',
      'thumbnail',
      'position',
      'is_finished',
    });
    expect(body['is_finished'], isTrue);
  });

  test('a null thumbnail from the server becomes an empty string', () {
    final e = Experience.fromJson({
      ...json,
      'thumbnail': null,
      'thumbnail_url': null,
    });
    expect(e.thumbnail, '');
    expect(e.thumbnailUrl, '');
  });
}
