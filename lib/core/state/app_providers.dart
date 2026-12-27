import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/inspector/data/analysis_cache_repository.dart';
import '../../features/inspector/data/audio_decoder_channel.dart';
import '../../features/vault/data/vault_repository.dart';
import '../database/app_database.dart';

/// Active bottom navigation tab index: `0 = Camelot`, `1 = BPM`, `2 = Library`.
final activeTabIndexProvider = StateProvider<int>((ref) => 0);

/// Shared BPM value synced between Inspect ("Send to Lab") and Lab Tap Tempo (v1.1).
final labBpmProvider = StateProvider<double>((ref) => 124.0);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  return VaultRepository(ref.watch(appDatabaseProvider));
});

final trackIdeasStreamProvider = StreamProvider<List<TrackIdea>>((ref) {
  return ref.watch(vaultRepositoryProvider).watchAllIdeas();
});

final analysisCacheRepositoryProvider = Provider<AnalysisCacheRepository>((ref) {
  return AnalysisCacheRepository(ref.watch(appDatabaseProvider));
});

final audioDecoderChannelProvider = Provider<AudioDecoderChannel>((ref) {
  return AudioDecoderChannel();
});
