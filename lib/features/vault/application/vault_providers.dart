import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/crypto/crypto_service.dart';
import '../../../core/database/app_database.dart';
import '../data/vault_item_lifecycle_repository.dart';
import '../data/vault_item_repository.dart';
import '../data/vault_password_history_store.dart';
import '../data/vault_tag_repository.dart';
import '../domain/vault_content_hasher.dart';
import '../domain/vault_item.dart';
import '../domain/vault_password_history_entry.dart';
import '../domain/vault_search_matcher.dart';
import '../domain/vault_tag.dart';

/// 密码库分区条目计数摘要
class VaultSectionCounts {
  const VaultSectionCounts({
    required this.all,
    required this.favorites,
    required this.trash,
  });

  final int all;
  final int favorites;
  final int trash;
}

/// 密码库筛选状态控制器
class VaultFilterNotifier extends Notifier<VaultFilter> {
  @override
  VaultFilter build() => const VaultFilter();

  void selectSection(VaultSection section) {
    state = state.copyWith(
      section: section,
      tagId: section == VaultSection.trash ? null : state.tagId,
    );
  }

  void selectTag(String? tagId) {
    state = state.copyWith(
      section: state.section == VaultSection.trash
          ? VaultSection.all
          : state.section,
      tagId: tagId,
    );
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void clearQuery() {
    state = state.copyWith(query: '');
  }
}

/// 当前选中的条目 ID(供宽屏主从分栏与快捷搜索定位共享)
class VaultSelectedItemIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? itemId) {
    state = itemId;
  }
}

final vaultContentHasherProvider = Provider<VaultContentHasher>((ref) {
  return VaultContentHasher(ref.watch(cryptoServiceProvider));
});

final vaultPasswordHistoryStoreProvider = Provider<VaultPasswordHistoryStore>((
  ref,
) {
  return VaultPasswordHistoryStore(db: ref.watch(appDatabaseProvider));
});

final vaultTagRepositoryProvider = Provider<VaultTagRepository>((ref) {
  return VaultTagRepository(
    db: ref.watch(appDatabaseProvider),
    contentHasher: ref.watch(vaultContentHasherProvider),
    deviceId: ref.watch(deviceIdProvider),
  );
});

final vaultItemRepositoryProvider = Provider<VaultItemRepository>((ref) {
  return VaultItemRepository(
    db: ref.watch(appDatabaseProvider),
    contentHasher: ref.watch(vaultContentHasherProvider),
    historyStore: ref.watch(vaultPasswordHistoryStoreProvider),
    deviceId: ref.watch(deviceIdProvider),
  );
});

final vaultItemLifecycleRepositoryProvider =
    Provider<VaultItemLifecycleRepository>((ref) {
      return VaultItemLifecycleRepository(
        db: ref.watch(appDatabaseProvider),
        contentHasher: ref.watch(vaultContentHasherProvider),
        historyStore: ref.watch(vaultPasswordHistoryStoreProvider),
        deviceId: ref.watch(deviceIdProvider),
      );
    });

final vaultTagsStreamProvider = StreamProvider<List<VaultTag>>((ref) {
  return ref.watch(vaultTagRepositoryProvider).watchTags();
});

final vaultAllItemsStreamProvider = StreamProvider<List<VaultItem>>((ref) {
  return ref.watch(vaultItemRepositoryProvider).watchAllVisibleItems();
});

final vaultPasswordHistoryProvider = StreamProvider.autoDispose
    .family<List<VaultPasswordHistoryEntry>, String>((ref, itemId) {
      return ref.watch(vaultPasswordHistoryStoreProvider).watchByItem(itemId);
    });

final vaultFilterProvider = NotifierProvider<VaultFilterNotifier, VaultFilter>(
  VaultFilterNotifier.new,
);

final vaultSelectedItemIdProvider =
    NotifierProvider<VaultSelectedItemIdNotifier, String?>(
      VaultSelectedItemIdNotifier.new,
    );

final vaultSectionCountsProvider = Provider<VaultSectionCounts>((ref) {
  final items = ref.watch(vaultAllItemsStreamProvider).value ?? const [];
  var all = 0;
  var favorites = 0;
  var trash = 0;
  for (final item in items) {
    if (item.isTrashed) {
      trash++;
    } else {
      all++;
      if (item.isFavorite) {
        favorites++;
      }
    }
  }
  return VaultSectionCounts(all: all, favorites: favorites, trash: trash);
});

final filteredVaultItemsProvider = Provider<AsyncValue<List<VaultItem>>>((ref) {
  final itemsAsync = ref.watch(vaultAllItemsStreamProvider);
  final filter = ref.watch(vaultFilterProvider);
  return itemsAsync.whenData(
    (items) => VaultSearchMatcher.applyFilter(items, filter),
  );
});
