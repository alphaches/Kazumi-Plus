import 'package:kazumi/modules/bangumi/bangumi_item.dart';

/// 根据 Bangumi 日历条目本身推算「更新至第几话」。
///
/// 日历接口不直接返回已播话数，但每条番剧带有首播日期与总话数（info 字段），
/// 按每周一话即可推算出当前已更新到第几话，无需为每部番剧额外请求分集接口。
class TimelineEpisodeProgress {
  const TimelineEpisodeProgress({
    this.latestEpisode,
    this.totalEpisodes,
    this.startDate,
    this.hint,
  });

  /// 当前已更新到第几话；无法推算或尚未开播时为 null。
  final int? latestEpisode;

  /// 总话数；info 中没有时可空。
  final int? totalEpisodes;

  /// 首播日期；无法解析时可空。
  final DateTime? startDate;

  /// 卡片副标题，例如「全 12 话 · 10月5日开播」。
  final String? hint;

  static final _totalPattern = RegExp(r'(?:全|共)?\s*([1-9]\d*)\s*(?:话|集)');
  static final _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static int? parseTotalEpisodes(String info) {
    final match = _totalPattern.firstMatch(info);
    if (match == null) return null;
    final value = int.tryParse(match.group(1)!);
    if (value == null || value <= 0 || value > 10000) return null;
    return value;
  }

  static DateTime? parseStartDate(String airDate) {
    final match = _datePattern.firstMatch(airDate.trim());
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  static TimelineEpisodeProgress? forItem(
    BangumiItem item, {
    required DateTime now,
  }) {
    final info = item.info;
    final airDate = item.airDate;
    final total = parseTotalEpisodes(info);
    final start = parseStartDate(airDate);
    final today = DateTime(now.year, now.month, now.day);
    int? latest;
    if (start != null) {
      final days = today.difference(start).inDays;
      if (days >= 0) {
        final aired = days ~/ 7 + 1;
        latest = total == null ? aired : (aired > total ? total : aired);
      } else if (total != null) {
        latest = 0;
      }
    }
    final hintParts = <String>[
      if (total != null) '全 $total 话',
      if (start != null) '${start.month}月${start.day}日开播',
    ];
    if (hintParts.isEmpty) return null;
    return TimelineEpisodeProgress(
      latestEpisode: latest != null && latest > 0 ? latest : null,
      totalEpisodes: total,
      startDate: start,
      hint: hintParts.join(' · '),
    );
  }
}
