import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/hash_utils.dart';
import '../data/analysis_cache_repository.dart';
import '../data/audio_decoder_channel.dart';
import '../domain/bpm_isolate.dart';

class InspectScreen extends ConsumerStatefulWidget {
  const InspectScreen({super.key});

  @override
  ConsumerState<InspectScreen> createState() => _InspectScreenState();
}

class _InspectScreenState extends ConsumerState<InspectScreen> {
  static const List<String> _supportedExts = ['mp3', 'wav', 'flac', 'm4a'];

  String? _filePath;
  String? _fileHash;
  AudioMetadata? _metadata;
  BpmRange _selectedRange = BpmRange.auto;
  BpmAnalysisResult? _analysis;
  double? _adjustedBpm;
  bool _isCached = false;
  bool _isAnalyzing = false;
  double _progress = 0.0;
  String _stageText = '';
  String? _errorMessage;

  StreamSubscription<DecodeProgressEvent>? _progressSub;

  @override
  void initState() {
    super.initState();
    _progressSub = ref
        .read(audioDecoderChannelProvider)
        .progressStream
        .listen(_onProgressEvent, onError: (_) {});
  }

  @override
  void dispose() {
    _progressSub?.cancel();
    super.dispose();
  }

  void _onProgressEvent(DecodeProgressEvent event) {
    if (!mounted || !_isAnalyzing) return;
    setState(() {
      _progress = event.progress;
      _stageText = switch (event.stage) {
        'decoding' => 'Decoding full track… ${(event.progress * 100).toStringAsFixed(0)}%',
        'completed' => 'Computing tempo & drift…',
        'cancelled' => 'Cancelled',
        'error' => 'Error while decoding',
        _ => event.stage,
      };
    });
  }

  Future<void> _pickAndInspect() async {
    setState(() => _errorMessage = null);

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _supportedExts,
    );
    if (picked == null || picked.files.isEmpty) return;

    final filePath = picked.files.single.path;
    if (filePath == null) {
      setState(() => _errorMessage = 'Could not access the selected file path.');
      return;
    }

    setState(() {
      _filePath = filePath;
      _fileHash = null;
      _metadata = null;
      _analysis = null;
      _adjustedBpm = null;
      _isCached = false;
      _errorMessage = null;
      _progress = 0;
    });

    try {
      final hash = await HashUtils.computeFastHash(filePath);
      final cached = await ref.read(analysisCacheRepositoryProvider).getByHash(hash);

      AudioMetadata? meta;
      try {
        meta = await ref.read(audioDecoderChannelProvider).readMetadata(filePath);
      } catch (_) {
        // Fallback metadata when native decoder isn't available (e.g. non-mobile preview).
        final size = await File(filePath).length();
        meta = AudioMetadata(
          codec: p.extension(filePath).replaceFirst('.', '').toUpperCase(),
          sampleRate: 44100,
          channels: 2,
          durationMs: cached?.durationMs ?? 0,
          fileSizeBytes: size,
        );
      }

      if (!mounted) return;
      setState(() {
        _fileHash = hash;
        _metadata = meta;
        if (cached != null) {
          _isCached = true;
          _selectedRange = BpmRange.fromLabel(cached.bpmRange);
          _analysis = BpmAnalysisResult(
            detectedBpm: cached.detectedBpm,
            confidence: cached.confidence,
            hasTempoDrift: cached.hasTempoDrift,
            energyBars: AnalysisCacheRepository.decodeEnergyBars(cached.energyBarsJson),
            bpmRange: _selectedRange,
          );
          _adjustedBpm = cached.detectedBpm;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Failed to inspect file: $e');
    }
  }

  Future<void> _startAnalysis() async {
    final path = _filePath;
    final hash = _fileHash;
    if (path == null || hash == null || _isAnalyzing) return;

    setState(() {
      _isAnalyzing = true;
      _isCached = false;
      _progress = 0.0;
      _stageText = 'Starting native decoder…';
      _errorMessage = null;
    });

    try {
      final decoder = ref.read(audioDecoderChannelProvider);
      final decodeResult = await decoder.analyzeFile(path);

      if (!mounted) return;
      setState(() => _stageText = 'Analyzing tempo in isolate…');

      final analysis = await analyzeBpmInIsolate(
        onsetEnvelope: decodeResult.onsetEnvelope,
        envelopeRateHz: decodeResult.envelopeRateHz,
        bpmRange: _selectedRange,
      );

      final entry = AnalysisCacheEntry(
        fileHash: hash,
        fileName: p.basename(path),
        durationMs: decodeResult.durationMs,
        detectedBpm: analysis.detectedBpm,
        confidence: analysis.confidence,
        bpmRange: analysis.bpmRange.label,
        hasTempoDrift: analysis.hasTempoDrift,
        energyBarsJson: AnalysisCacheRepository.encodeEnergyBars(analysis.energyBars),
        analyzedAt: DateTime.now().millisecondsSinceEpoch,
      );
      await ref.read(analysisCacheRepositoryProvider).save(entry);

      if (!mounted) return;
      setState(() {
        _analysis = analysis;
        _adjustedBpm = analysis.detectedBpm;
        _isAnalyzing = false;
        _progress = 1.0;
        _stageText = '';
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _stageText = '';
        if (e.code != 'CANCELLED') {
          _errorMessage = e.message ?? 'Native decoding error (${e.code}).';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _stageText = '';
        _errorMessage = 'Analysis failed: $e';
      });
    }
  }

  Future<void> _cancelAnalysis() async {
    await ref.read(audioDecoderChannelProvider).cancelAnalysis();
    if (!mounted) return;
    setState(() {
      _isAnalyzing = false;
      _stageText = '';
      _progress = 0;
    });
  }

  void _sendToLab() {
    final bpm = _adjustedBpm;
    if (bpm == null || bpm <= 0) return;
    ref.read(labBpmProvider.notifier).state = bpm;
    ref.read(activeTabIndexProvider.notifier).state = 0;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sent ${bpm.toStringAsFixed(1)} BPM to Lab.')),
    );
  }

  String _formatDuration(int ms) {
    final totalSec = (ms / 1000).round();
    final min = totalSec ~/ 60;
    final sec = totalSec % 60;
    return '$min:${sec.toString().padLeft(2, '0')}';
  }

  String _formatFileSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DJNeed · Inspect'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentCyan,
              foregroundColor: const Color(0xFF001A1F),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _isAnalyzing ? null : _pickAndInspect,
            icon: const Icon(Icons.audio_file_outlined),
            label: Text(
              _filePath == null ? 'Select Audio File (MP3 / WAV / FLAC / M4A)' : 'Change Audio File',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentCoral.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.accentCoral.withValues(alpha: 0.5)),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: AppTheme.accentCoral, fontSize: 12.5),
              ),
            ),
          ],
          if (_metadata != null) ...[
            const SizedBox(height: 16),
            _buildMetadataCard(_metadata!),
            const SizedBox(height: 16),
            _buildAnalyzerCard(),
          ],
          if (_analysis != null && _adjustedBpm != null) ...[
            const SizedBox(height: 16),
            _buildResultCard(_analysis!, _adjustedBpm!),
          ],
          if (_metadata == null && _errorMessage == null) ...[
            const SizedBox(height: 48),
            const Column(
              children: [
                Icon(Icons.graphic_eq_rounded, size: 54, color: AppTheme.textMuted),
                SizedBox(height: 12),
                Text(
                  'Full-Track Offline Analyzer',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'Low-memory streaming DSP with fast SQLite hash cache.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetadataCard(AudioMetadata meta) {
    final quality = meta.qualityLabel;
    final badgeColor = switch (quality) {
      'Lossless' => AppTheme.accentEmerald,
      'High 320 kbps' => AppTheme.accentCyan,
      _ => AppTheme.accentAmber,
    };
    final title = meta.title?.isNotEmpty == true
        ? meta.title!
        : p.basenameWithoutExtension(_filePath ?? 'Track');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: meta.coverArtBytes != null
                  ? Image.memory(
                      meta.coverArtBytes!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 72,
                      height: 72,
                      color: AppTheme.bgElevated,
                      child: const Icon(Icons.album_rounded, size: 36, color: AppTheme.textMuted),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  if (meta.artist?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta.artist!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: badgeColor.withValues(alpha: 0.55)),
                    ),
                    child: Text(
                      quality,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      _MetaItem(meta.codec),
                      if (meta.bitrateKbps != null) _MetaItem('${meta.bitrateKbps} kbps'),
                      _MetaItem('${(meta.sampleRate / 1000).toStringAsFixed(1)} kHz'),
                      _MetaItem('${meta.channels} ch'),
                      _MetaItem(_formatDuration(meta.durationMs)),
                      _MetaItem(_formatFileSize(meta.fileSizeBytes)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyzerCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'BPM Range',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BpmRange.values.map((range) {
                return ChoiceChip(
                  label: Text(range.label),
                  selected: _selectedRange == range,
                  onSelected: _isAnalyzing
                      ? null
                      : (_) => setState(() => _selectedRange = range),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            if (_isAnalyzing) ...[
              LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                backgroundColor: AppTheme.bgElevated,
                color: AppTheme.accentCyan,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _stageText,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _cancelAnalysis,
                    icon: const Icon(Icons.close_rounded, size: 16, color: AppTheme.accentCoral),
                    label: const Text('Cancel', style: TextStyle(color: AppTheme.accentCoral)),
                  ),
                ],
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.accentCyan),
                    foregroundColor: AppTheme.accentCyan,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _startAnalysis,
                  icon: const Icon(Icons.analytics_outlined),
                  label: Text(
                    _analysis == null ? 'Analyze Full-Track BPM' : 'Re-analyze BPM',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BpmAnalysisResult result, double bpm) {
    final confidencePct = (result.confidence * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          bpm.toStringAsFixed(1),
                          style: AppTheme.monoReadout.copyWith(
                            fontSize: 38,
                            color: AppTheme.accentCyan,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'BPM',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Confidence: $confidencePct% · Range: ${result.bpmRange.label}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
                if (_isCached)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentEmerald.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.5)),
                    ),
                    child: const Text(
                      'Cached',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accentEmerald,
                      ),
                    ),
                  ),
              ],
            ),
            if (result.hasTempoDrift) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.accentAmber.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.accentAmber.withValues(alpha: 0.55)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppTheme.accentAmber, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tempo drift detected between track halves. Live/disco recordings may vary.',
                        style: TextStyle(fontSize: 12, color: AppTheme.accentAmber),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Text(
              'Beat Energy Overview',
              style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(
                painter: _EnergyBarsPainter(bars: result.energyBars),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => setState(() => _adjustedBpm = (bpm / 2).clamp(30.0, 300.0)),
                  child: const Text('÷2'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => setState(() => _adjustedBpm = (bpm * 2).clamp(30.0, 300.0)),
                  child: const Text('×2'),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.accentCyan,
                    foregroundColor: const Color(0xFF001A1F),
                  ),
                  onPressed: _sendToLab,
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('Send to Lab', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTheme.monoReadout.copyWith(fontSize: 11, color: AppTheme.textSecondary),
    );
  }
}

class _EnergyBarsPainter extends CustomPainter {
  const _EnergyBarsPainter({required this.bars});
  final List<double> bars;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    final barCount = bars.length;
    final slotWidth = size.width / barCount;
    final barWidth = (slotWidth * 0.62).clamp(1.5, 6.0);
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < barCount; i++) {
      final norm = bars[i].clamp(0.05, 1.0);
      final h = norm * size.height;
      final x = i * slotWidth + (slotWidth - barWidth) / 2;
      final y = (size.height - h) / 2;

      paint.color = Color.lerp(
        AppTheme.accentCyan.withValues(alpha: 0.45),
        AppTheme.accentCyan,
        norm,
      )!;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, h),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnergyBarsPainter oldDelegate) {
    return oldDelegate.bars != bars;
  }
}
