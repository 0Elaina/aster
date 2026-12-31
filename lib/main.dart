import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sodium/sodium_sumo.dart';

import 'app/app.dart';
import 'app/bootstrap_error_app.dart';
import 'core/crypto/crypto_service.dart';
import 'core/database/app_database.dart';
import 'core/database/local_database_opener.dart';
import 'core/error/app_exception.dart';
import 'core/error/global_error_handler.dart';
import 'core/logging/app_logger.dart';
import 'core/platform/desktop_window_bootstrap.dart';
import 'core/storage/app_storage_paths.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initPlatformWindow();
  await _bootstrapAndRun();
}

Future<void> _bootstrapAndRun() async {
  AppDatabase? database;
  try {
    final storagePaths = await const AppStoragePathsResolver().resolve();
    await storagePaths.ensureCreated();

    final logger = await createAppLogger(logsDir: storagePaths.logsDir);
    installGlobalErrorHandlers(logger);

    final sodium = await SodiumSumoInit.init();

    const opener = LocalDatabaseOpener();
    final db = AppDatabase(
      opener.openFile(file: File(storagePaths.vaultFilePath)),
    );
    database = db;
    final String deviceId;
    try {
      deviceId = await db.ensureDeviceId();
    } catch (e, st) {
      throw opener.mapSqliteError(e, st);
    }

    logger.i(
      'Aster 启动初始化完成: portable=${storagePaths.isPortable}, root=${storagePaths.rootDir.path}',
    );

    runApp(
      ProviderScope(
        overrides: [
          appStoragePathsProvider.overrideWithValue(storagePaths),
          appLoggerProvider.overrideWithValue(logger),
          sodiumProvider.overrideWithValue(sodium),
          appDatabaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
          deviceIdProvider.overrideWithValue(deviceId),
        ],
        child: const AsterApp(),
      ),
    );
  } catch (e) {
    if (database != null) {
      unawaited(database.close());
    }
    runApp(
      BootstrapErrorApp(
        message: resolveUserErrorMessage(e),
        onRetry: () => unawaited(_bootstrapAndRun()),
      ),
    );
  }
}
