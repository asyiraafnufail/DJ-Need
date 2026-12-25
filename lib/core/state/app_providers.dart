import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/inspector/data/analysis_cache_repository.dart';
import '../../features/inspector/data/audio_decoder_channel.dart';
import '../../features/vault/data/vault_repository.dart';
import '../database/app_database.dart';

/// Active bottom navigation tab index: `0 = Lab`, `1 = Inspect`, `2 = Vault`.
final activeTabIndexProvider = StateProvider<int>((ref) => 0);

/// Shared BPM value synced between Inspect ("Send to Lab") and Lab Tap Tempo.
final labBpmProvider = StateProvider<double>((ref) => 124.0);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  return VaultRepository(ref.watch(appDatabaseProvider));
});

final mashupPairsStreamProvider = StreamProvider<List<MashupPair>>((ref) {
  return ref.watch(vaultRepositoryProvider).watchAllPairs();
});

final analysisCacheRepositoryProvider = Provider<AnalysisCacheRepository>((ref) {
  return AnalysisCacheRepository(ref.watch(appDatabaseProvider));
});

final audioDecoderChannelProvider = Provider<AudioDecoderChannel>((ref) {
  return AudioDecoderChannel();
});
