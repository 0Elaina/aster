import '../domain/vault_custom_field.dart';
import '../domain/vault_item.dart';

/// 密码条目本地多词分词检索与相关性排序工具
abstract final class VaultSearchMatcher {
  /// 按筛选条件过滤并按匹配权重排序(搜索态按相关性优先, 浏览态保持收藏与时间序)
  static List<VaultItem> applyFilter(
    List<VaultItem> items,
    VaultFilter filter,
  ) {
    final tokens = _tokenize(filter.query);
    final scored = <({VaultItem item, int score})>[];

    for (final item in items) {
      if (!_matchesSectionAndTag(item, filter)) {
        continue;
      }
      if (tokens.isEmpty) {
        scored.add((item: item, score: 0));
        continue;
      }
      final score = scoreItem(item, tokens);
      if (score > 0) {
        scored.add((item: item, score: score));
      }
    }

    if (tokens.isNotEmpty) {
      scored.sort((a, b) {
        final scoreDiff = b.score.compareTo(a.score);
        if (scoreDiff != 0) {
          return scoreDiff;
        }
        return b.item.updatedAt.compareTo(a.item.updatedAt);
      });
    }

    return scored.map((entry) => entry.item).toList(growable: false);
  }

  /// 全局快捷搜索(仅检索未进回收站的活跃条目)
  static List<VaultItem> searchActiveItems(
    List<VaultItem> items,
    String query,
  ) {
    final active = items
        .where((item) => !item.isTrashed)
        .toList(growable: false);
    final tokens = _tokenize(query);
    if (tokens.isEmpty) {
      return active;
    }

    final scored = <({VaultItem item, int score})>[];
    for (final item in active) {
      final score = scoreItem(item, tokens);
      if (score > 0) {
        scored.add((item: item, score: score));
      }
    }

    scored.sort((a, b) {
      final scoreDiff = b.score.compareTo(a.score);
      if (scoreDiff != 0) {
        return scoreDiff;
      }
      return b.item.updatedAt.compareTo(a.item.updatedAt);
    });
    return scored.map((e) => e.item).toList(growable: false);
  }

  /// 计算单个条目对查询词列表的综合匹配分(任一词未命中返回 0)
  ///
  /// 隐藏遮罩类型的自定义字段仅匹配字段名, 不参与值检索, 避免搜索探测敏感值
  static int scoreItem(VaultItem item, List<String> tokens) {
    final title = item.title.toLowerCase();
    final username = item.username.toLowerCase();
    final urls = item.urls.map((u) => u.toLowerCase()).toList(growable: false);
    final tagNames = item.tags
        .map((t) => t.name.toLowerCase())
        .toList(growable: false);
    final notes = item.notes.toLowerCase();
    final customLabels = item.customFields
        .map((f) => f.label.toLowerCase())
        .toList(growable: false);
    final visibleCustomValues = item.customFields
        .where((f) => f.kind == VaultCustomFieldKind.text)
        .map((f) => f.value.toLowerCase())
        .toList(growable: false);

    var totalScore = 0;
    for (final token in tokens) {
      var tokenScore = 0;
      if (title == token) {
        tokenScore += 120;
      } else if (title.startsWith(token)) {
        tokenScore += 90;
      } else if (title.contains(token)) {
        tokenScore += 60;
      }

      if (username.contains(token)) {
        tokenScore += 45;
      }
      if (urls.any((u) => u.contains(token))) {
        tokenScore += 40;
      }
      if (tagNames.any((t) => t.contains(token))) {
        tokenScore += 35;
      }
      if (customLabels.any((l) => l.contains(token))) {
        tokenScore += 20;
      }
      if (visibleCustomValues.any((v) => v.contains(token))) {
        tokenScore += 15;
      }
      if (notes.contains(token)) {
        tokenScore += 10;
      }

      if (tokenScore == 0) {
        return 0;
      }
      totalScore += tokenScore;
    }

    return item.isFavorite ? totalScore + 5 : totalScore;
  }

  static bool _matchesSectionAndTag(VaultItem item, VaultFilter filter) {
    switch (filter.section) {
      case VaultSection.all:
        if (item.isTrashed) {
          return false;
        }
      case VaultSection.favorites:
        if (item.isTrashed || !item.isFavorite) {
          return false;
        }
      case VaultSection.trash:
        if (!item.isTrashed) {
          return false;
        }
    }

    final tagId = filter.tagId;
    if (tagId != null && filter.section != VaultSection.trash) {
      return item.tags.any((t) => t.id == tagId);
    }
    return true;
  }

  static List<String> _tokenize(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const <String>[];
    }
    return trimmed
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
  }
}
