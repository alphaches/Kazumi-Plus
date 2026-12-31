import 'package:flutter_test/flutter_test.dart';
import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/pages/timeline/timeline_episode_progress.dart';

BangumiItem _item({String info = '', String airDate = ''}) => BangumiItem(
  id: 1,
  type: 2,
  name: 'test',
  nameCn: 'test',
  summary: '',
  airDate: airDate,
  airWeekday: 1,
  rank: 0,
  images: const {},
  tags: const [],
  alias: const [],
  ratingScore: 0,
  votes: 0,
  votesCount: const [],
  info: info,
);

void main() {
  test('parses total episode counts from calendar info', () {
    expect(TimelineEpisodeProgress.parseTotalEpisodes('12话 / 2026年10月5日'), 12);
    expect(TimelineEpisodeProgress.parseTotalEpisodes('全 24 话'), 24);
    expect(TimelineEpisodeProgress.parseTotalEpisodes('共13集'), 13);
    expect(TimelineEpisodeProgress.parseTotalEpisodes('2026年10月5日'), isNull);
    expect(TimelineEpisodeProgress.parseTotalEpisodes(''), isNull);
  });

  test('parses strict start dates only', () {
    expect(TimelineEpisodeProgress.parseStartDate('2026-10-05'), DateTime(2026, 10, 5));
    expect(TimelineEpisodeProgress.parseStartDate('2026-02-30'), isNull);
    expect(TimelineEpisodeProgress.parseStartDate('invalid'), isNull);
  });

  test('computes the aired episode from start date and total', () {
    final item = _item(info: '12话 / 2026年10月5日', airDate: '2026-10-05');
    final startDay = TimelineEpisodeProgress.forItem(
      item,
      now: DateTime(2026, 10, 5),
    )!;
    expect(startDay.latestEpisode, 1);
    expect(startDay.hint, '全 12 话 · 10月5日开播');
    expect(
      TimelineEpisodeProgress.forItem(item, now: DateTime(2026, 10, 12))!.latestEpisode,
      2,
    );
    // Caps at the total episode count.
    expect(
      TimelineEpisodeProgress.forItem(item, now: DateTime(2027, 1, 1))!.latestEpisode,
      12,
    );
  });

  test('upcoming or unknown dates do not claim an episode', () {
    final upcoming = _item(info: '12话', airDate: '2026-10-05');
    final before = TimelineEpisodeProgress.forItem(
      upcoming,
      now: DateTime(2026, 10, 1),
    )!;
    expect(before.latestEpisode, isNull);
    expect(before.hint, '全 12 话 · 10月5日开播');

    final unknown = _item(info: '12话');
    final noDate = TimelineEpisodeProgress.forItem(
      unknown,
      now: DateTime(2026, 10, 5),
    )!;
    expect(noDate.latestEpisode, isNull);
    expect(noDate.hint, '全 12 话');

    expect(
      TimelineEpisodeProgress.forItem(_item(), now: DateTime(2026, 10, 5)),
      isNull,
    );
  });
}
