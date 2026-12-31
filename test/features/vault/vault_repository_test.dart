import 'package:aster/core/crypto/crypto_service.dart';
import 'package:aster/core/database/app_database.dart';
import 'package:aster/core/database/local_database_opener.dart';
import 'package:aster/core/error/app_error_code.dart';
import 'package:aster/core/error/app_exception.dart';
import 'package:aster/features/vault/data/vault_item_lifecycle_repository.dart';
import 'package:aster/features/vault/data/vault_item_repository.dart';
import 'package:aster/features/vault/data/vault_password_history_store.dart';
import 'package:aster/features/vault/data/vault_tag_repository.dart';
import 'package:aster/features/vault/domain/vault_content_hasher.dart';
import 'package:aster/features/vault/domain/vault_custom_field.dart';
import 'package:aster/features/vault/domain/vault_item.dart';
import 'package:aster/features/vault/domain/vault_search_matcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sodium/sodium_sumo.dart';

void main() {
  late CryptoService crypto;
  late AppDatabase db;
  late VaultPasswordHistoryStore historyStore;
  late VaultTagRepository tagRepo;
  late VaultItemRepository itemRepo;
  late VaultItemLifecycleRepository lifecycleRepo;
  late DateTime clock;

  setUpAll(() async {
    final sodium = await SodiumSumoInit.init();
    crypto = CryptoService(sodium);
  });

  setUp(() {
    clock = DateTime(2026, 12, 31, 10, 0, 0);
    db = AppDatabase(const LocalDatabaseOpener().openInMemory());
    final hasher = VaultContentHasher(crypto);
    historyStore = VaultPasswordHistoryStore(db: db);
    tagRepo = VaultTagRepository(
      db: db,
      contentHasher: hasher,
      deviceId: 'device-a',
      nowProvider: () => clock,
    );
    itemRepo = VaultItemRepository(
      db: db,
      contentHasher: hasher,
      historyStore: historyStore,
      deviceId: 'device-a',
      nowProvider: () => clock,
    );
    lifecycleRepo = VaultItemLifecycleRepository(
      db: db,
      contentHasher: hasher,
      historyStore: historyStore,
      deviceId: 'device-a',
      nowProvider: () => clock,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('标签去重、重命名冲突、删除同步刷新关联条目(含回收站)指纹与软删复活', () async {
    final work = await tagRepo.createOrGetTag('Work');
    final workAgain = await tagRepo.createOrGetTag('  work  ');
    expect(workAgain.id, equals(work.id));

    final personal = await tagRepo.createOrGetTag('个人');
    await expectLater(
      tagRepo.renameTag(personal.id, 'WORK'),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.validationFailure,
        ),
      ),
    );

    final activeItem = await itemRepo.createItem(
      VaultItemDraft(
        title: 'GitHub',
        username: 'dev@example.com',
        password: 'P1',
        tagIds: [work.id, personal.id],
      ),
    );
    final trashedItem = await itemRepo.createItem(
      VaultItemDraft(
        title: 'Legacy',
        username: 'old@example.com',
        password: 'P2',
        tagIds: [work.id],
      ),
    );

    var tags = await tagRepo.listTags();
    expect(tags.firstWhere((t) => t.id == work.id).itemCount, 2);

    await lifecycleRepo.moveToTrash(trashedItem.id);
    tags = await tagRepo.listTags();
    expect(tags.firstWhere((t) => t.id == work.id).itemCount, 1);

    final beforeDelete = {
      for (final item in await itemRepo.listAllVisibleItems()) item.id: item,
    };

    clock = clock.add(const Duration(minutes: 10));
    await tagRepo.deleteTag(work.id);
    expect((await tagRepo.listTags()).where((t) => t.id == work.id), isEmpty);

    // 活跃条目与回收站条目的标签、版本、指纹与更新时间应同步刷新
    final afterDelete = {
      for (final item in await itemRepo.listAllVisibleItems()) item.id: item,
    };
    final activeAfter = afterDelete[activeItem.id]!;
    final trashedAfter = afterDelete[trashedItem.id]!;

    expect(activeAfter.tags.map((t) => t.id), [personal.id]);
    expect(activeAfter.revision, beforeDelete[activeItem.id]!.revision + 1);
    expect(
      activeAfter.contentHash,
      isNot(equals(beforeDelete[activeItem.id]!.contentHash)),
    );
    expect(activeAfter.updatedAt, clock);

    expect(trashedAfter.tags, isEmpty);
    expect(trashedAfter.revision, beforeDelete[trashedItem.id]!.revision + 1);
    expect(
      trashedAfter.contentHash,
      isNot(equals(beforeDelete[trashedItem.id]!.contentHash)),
    );
    expect(trashedAfter.updatedAt, clock);

    final revived = await tagRepo.createOrGetTag('Work');
    expect(revived.id, equals(work.id));
  });

  test('条目创建保留隐藏字段首尾空白、修改自动留存密码历史、一键恢复与复制为新条目', () async {
    final tag = await tagRepo.createOrGetTag('常用');
    final created = await itemRepo.createItem(
      VaultItemDraft(
        title: 'Google',
        username: 'alice@gmail.com',
        password: 'OldPassword!1',
        urls: ['https://accounts.google.com', ' https://mail.google.com '],
        notes: '主力邮箱',
        customFields: const [
          VaultCustomField(
            id: '',
            label: ' 恢复码 ',
            value: ' ABCD-1234 ',
            kind: VaultCustomFieldKind.hidden,
          ),
        ],
        tagIds: [tag.id],
        isFavorite: true,
      ),
    );

    expect(created.revision, 1);
    expect(created.urls, [
      'https://accounts.google.com',
      'https://mail.google.com',
    ]);
    expect(created.tags.map((t) => t.name), ['常用']);
    expect(created.customFields.single.id, isNotEmpty);
    expect(created.customFields.single.label, '恢复码');
    expect(created.customFields.single.value, ' ABCD-1234 ');

    clock = clock.add(const Duration(minutes: 5));
    final updated = await itemRepo.updateItem(
      created.id,
      VaultItemDraft(
        title: 'Google 主账号',
        username: 'alice@gmail.com',
        password: 'NewPassword!2',
        urls: created.urls,
        notes: created.notes,
        customFields: created.customFields,
        tagIds: [tag.id],
        isFavorite: true,
      ),
    );
    expect(updated.revision, 2);
    expect(updated.contentHash, isNot(equals(created.contentHash)));

    var history = await historyStore.watchByItem(created.id).first;
    expect(history, hasLength(1));
    expect(history.single.password, 'OldPassword!1');

    clock = clock.add(const Duration(minutes: 5));
    await lifecycleRepo.restorePasswordFromHistory(
      itemId: created.id,
      historyId: history.single.id,
    );
    final restoredList = await itemRepo.listAllVisibleItems();
    expect(restoredList.single.password, 'OldPassword!1');
    history = await historyStore.watchByItem(created.id).first;
    expect(history.map((h) => h.password), ['NewPassword!2', 'OldPassword!1']);

    final duplicated = await itemRepo.duplicateItem(created.id);
    expect(duplicated.id, isNot(equals(created.id)));
    expect(duplicated.title, 'Google 主账号 (副本)');
    expect(duplicated.isFavorite, isFalse);
    expect(duplicated.tags.map((t) => t.id), [tag.id]);
  });

  test('回收站恢复、批量清空回收站清空敏感明文与历史并保留同步墓碑', () async {
    final tag = await tagRepo.createOrGetTag('网络');
    final item1 = await itemRepo.createItem(
      VaultItemDraft(
        title: 'Router',
        username: 'admin',
        password: 'SecretRouterPassword',
        notes: '客厅路由器',
        tagIds: [tag.id],
      ),
    );
    final item2 = await itemRepo.createItem(
      const VaultItemDraft(
        title: 'NAS',
        username: 'root',
        password: 'NasPassword1',
      ),
    );
    await itemRepo.updateItem(
      item2.id,
      const VaultItemDraft(
        title: 'NAS',
        username: 'root',
        password: 'NasPassword2',
      ),
    );

    // 活跃条目不可绕过回收站直接彻底删除
    await expectLater(
      lifecycleRepo.purgeItem(item1.id),
      throwsA(
        isA<AppException>().having(
          (e) => e.errorCode,
          'errorCode',
          AppErrorCode.validationFailure,
        ),
      ),
    );

    await lifecycleRepo.moveToTrash(item1.id);
    var visible = await itemRepo.listAllVisibleItems();
    expect(visible.firstWhere((e) => e.id == item1.id).isTrashed, isTrue);

    await lifecycleRepo.restoreFromTrash(item1.id);
    visible = await itemRepo.listAllVisibleItems();
    expect(visible.firstWhere((e) => e.id == item1.id).isTrashed, isFalse);

    await lifecycleRepo.moveToTrash(item1.id);
    await lifecycleRepo.moveToTrash(item2.id);
    final purgedCount = await lifecycleRepo.emptyTrash();
    expect(purgedCount, 2);
    expect(await itemRepo.listAllVisibleItems(), isEmpty);

    for (final id in [item1.id, item2.id]) {
      final raw = await (db.select(
        db.vaultItems,
      )..where((t) => t.id.equals(id))).getSingle();
      expect(raw.deletedAt, isNotNull);
      expect(raw.trashedAt, isNull);
      expect(raw.title, isEmpty);
      expect(raw.username, isEmpty);
      expect(raw.password, isEmpty);
      expect(raw.notes, isEmpty);
      expect(await historyStore.watchByItem(id).first, isEmpty);
    }
    expect(await db.select(db.vaultItemTags).get(), isEmpty);
  });

  test('本地多词检索按相关性排序且不泄露隐藏自定义字段明文值', () async {
    final tag = await tagRepo.createOrGetTag('云服务');
    await itemRepo.createItem(
      VaultItemDraft(
        title: 'Cloudflare',
        username: 'ops@acme.io',
        password: 'TopSecretPassword',
        urls: const ['https://dash.cloudflare.com'],
        customFields: const [
          VaultCustomField(
            id: 'f1',
            label: '恢复密钥',
            value: 'HIDDEN-TOKEN-999',
            kind: VaultCustomFieldKind.hidden,
          ),
          VaultCustomField(
            id: 'f2',
            label: '区域',
            value: 'ap-east',
            kind: VaultCustomFieldKind.text,
          ),
        ],
        tagIds: [tag.id],
      ),
    );
    await itemRepo.createItem(
      const VaultItemDraft(
        title: 'GitHub',
        username: 'dev@acme.io',
        notes: 'cloudflare worker 镜像',
      ),
    );

    final all = await itemRepo.listAllVisibleItems();

    final byKeyword = VaultSearchMatcher.searchActiveItems(all, 'cloudflare');
    expect(byKeyword.map((e) => e.title), ['Cloudflare', 'GitHub']);

    final multiToken = VaultSearchMatcher.searchActiveItems(all, '云服务 ap-east');
    expect(multiToken.map((e) => e.title), ['Cloudflare']);

    expect(
      VaultSearchMatcher.searchActiveItems(all, 'HIDDEN-TOKEN-999'),
      isEmpty,
    );
    expect(
      VaultSearchMatcher.searchActiveItems(all, '恢复密钥').map((e) => e.title),
      ['Cloudflare'],
    );
  });
}
