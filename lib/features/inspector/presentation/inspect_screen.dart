import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/hash_utils.dart';
import '../../../core/widgets/studio_components.dart';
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
        'decoding' => 'Decoding audio… ${(event.progress * 100).toStringAsFixed(0)}%',
        'completed' => 'Calculating tempo…',
        'cancelled' => 'Cancelled',
        'error' => 'Error while decoding',
        _ => event.stage,
      };
    });
  }

  Future<void> _pickAndInspect() async {
    HapticFeedback.selectionClick();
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

    HapticFeedback.lightImpact();
    setState(() {
      _isAnalyzing = true;
      _isCached = false;
      _progress = 0.0;
      _stageText = 'Starting decoder…';
      _errorMessage = null;
    });

    try {
      final decoder = ref.read(audioDecoderChannelProvider);
      final decodeResult = await decoder.analyzeFile(path);

      if (!mounted) return;
      setState(() => _stageText = 'Analyzing tempo…');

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
    HapticFeedback.selectionClick();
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
    HapticFeedback.lightImpact();
    ref.read(labBpmProvider.notifier).state = bpm;
    ref.read(activeTabIndexProvider.notifier).state = 0;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sent ${bpm.toStringAsFixed(1)} BPM to Lab.')),
    );
  }

  Future<void> _saveToVault() async {
    final meta = _metadata;
    final bpm = _adjustedBpm;
    final title = meta?.title?.isNotEmpty == true
        ? meta!.title!
        : p.basenameWithoutExtension(_filePath ?? 'Untitled Track');
    final idea = TrackIdea(
      id: const Uuid().v4(),
      title: title,
      artist: meta?.artist ?? '',
      tag: 'Idea',
      bpm: bpm,
      camelotKey: null,
      notes: '',
      isDone: false,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await ref.read(vaultRepositoryProvider).upsertIdea(idea);
    if (mounted) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "$title" to Vault.')),
      );
    }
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
    final topPad = MinimalHeader.topClearance(context);
    final bottomPad = MinimalHeader.bottomNavClearance(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              topPad,
              AppTheme.pagePadding,
              bottomPad,
            ),
            children: [
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.accentDanger.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                      border: Border.all(
                        color: AppTheme.accentDanger.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: AppTheme.accentDanger,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.sectionGap),
                ],
                if (_metadata == null)
                  _buildEmptyPicker()
                else ...[
                  _buildMetadataCard(_metadata!),
                  const SizedBox(height: AppTheme.sectionGap),
                  _buildAnalyzerCard(),
                  if (_analysis != null && _adjustedBpm != null) ...[
                    const SizedBox(height: AppTheme.sectionGap),
                    _buildResultCard(_analysis!, _adjustedBpm!),
                  ],
                ],
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: MinimalHeader(
              title: 'Inspect',
              actions: _metadata != null
                  ? [
                      MinimalIconButton(
                        icon: Icons.folder_open_rounded,
                        tooltip: 'Change file',
                        isCircular: true,
                        onTap: _isAnalyzing ? () {} : _pickAndInspect,
                      ),
                    ]
                  : const [],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPicker() {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.bgElevated,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.graphic_eq_rounded,
              size: 30,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Analyze local audio',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Full-track offline BPM detection with low-memory streaming and SQLite cache.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              MinimalTag(label: 'MP3', color: AppTheme.textSecondary),
              MinimalTag(label: 'WAV', color: AppTheme.textSecondary),
              MinimalTag(label: 'FLAC', color: AppTheme.textSecondary),
              MinimalTag(label: 'M4A', color: AppTheme.textSecondary),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: AppTheme.controlHeight,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.textPrimary,
                foregroundColor: AppTheme.bgScaffold,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                ),
              ),
              onPressed: _pickAndInspect,
              child: const Text(
                'Select Audio File',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataCard(AudioMetadata meta) {
    final quality = meta.qualityLabel;
    final badgeColor = switch (quality) {
      'Lossless' => AppTheme.accentSage,
      'High 320 kbps' => AppTheme.accentSlate,
      _ => AppTheme.accentSand,
    };
    final title = meta.title?.isNotEmpty == true
        ? meta.title!
        : p.basenameWithoutExtension(_filePath ?? 'Track');

    return SurfaceCard(
      title: 'Metadata',
      trailing: MinimalTag(label: quality, color: badgeColor),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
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
                        child: const Icon(
                          Icons.album_rounded,
                          size: 32,
                          color: AppTheme.textMuted,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.5,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta.artist?.isNotEmpty == true ? meta.artist! : 'Unknown Artist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.elementGap),
          GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppTheme.gridGap,
            crossAxisSpacing: AppTheme.gridGap,
            childAspectRatio: 1.8,
            children: [
              _SpecCell('Codec', meta.codec),
              _SpecCell(
                'Bitrate',
                meta.bitrateKbps != null ? '${meta.bitrateKbps}k' : 'PCM',
              ),
              _SpecCell('Sample Rate', '${(meta.sampleRate / 1000).toStringAsFixed(1)} kHz'),
              _SpecCell('Channels', '${meta.channels} ch'),
              _SpecCell('Duration', _formatDuration(meta.durationMs)),
              _SpecCell('Size', _formatFileSize(meta.fileSizeBytes)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzerCard() {
    return SurfaceCard(
      title: 'BPM Range',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PillSegmentedControl<BpmRange>(
            values: BpmRange.values,
            selected: _selectedRange,
            labelBuilder: (r) => r.label,
            enabled: !_isAnalyzing,
            onSelected: (r) => setState(() => _selectedRange = r),
          ),
          const SizedBox(height: AppTheme.elementGap),
          if (_isAnalyzing) ...[
            InsetBox(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_stageText, style: AppTheme.caption),
                      Text(
                        '${(_progress * 100).toStringAsFixed(0)}%',
                        style: AppTheme.monoReadout.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    child: LinearProgressIndicator(
                      value: _progress > 0 ? _progress : null,
                      backgroundColor: AppTheme.bgCard,
                      color: AppTheme.textPrimary,
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.gridGap),
            SizedBox(
              height: AppTheme.controlHeight,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.accentDanger.withValues(alpha: 0.5)),
                  foregroundColor: AppTheme.accentDanger,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  ),
                ),
                onPressed: _cancelAnalysis,
                child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ] else
            SizedBox(
              height: AppTheme.controlHeight,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.textPrimary,
                  foregroundColor: AppTheme.bgScaffold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  ),
                ),
                onPressed: _startAnalysis,
                child: Text(
                  _analysis == null ? 'Analyze Full-Track BPM' : 'Re-analyze BPM',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResultCard(BpmAnalysisResult result, double bpm) {
    final confidencePct = (result.confidence * 100).round();

    return SurfaceCard(
      title: 'Result',
      trailing: _isCached
          ? const MinimalTag(label: 'Cached', color: AppTheme.accentSage)
          : MinimalTag(label: result.bpmRange.label, color: AppTheme.textSecondary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InsetBox(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      bpm.toStringAsFixed(1),
                      style: AppTheme.monoReadout.copyWith(fontSize: 44, height: 1.0),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'BPM',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('Confidence', style: AppTheme.caption),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: result.confidence.clamp(0.0, 1.0),
                          backgroundColor: AppTheme.bgCard,
                          color: AppTheme.textSecondary,
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$confidencePct%',
                      style: AppTheme.monoReadout.copyWith(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (result.hasTempoDrift) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentSand.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Tempo drift detected between track halves. Live or disco recordings may vary.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.accentSand,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Text('Beat Energy', style: AppTheme.caption),
          const SizedBox(height: 8),
          InsetBox(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: SizedBox(
              height: 54,
              width: double.infinity,
              child: CustomPaint(
                painter: _MinimalEnergyPainter(bars: result.energyBars),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.elementGap),
          Row(
            children: [
              _RatioButton(
                label: '÷2',
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _adjustedBpm = (bpm / 2).clamp(30.0, 300.0));
                },
              ),
              const SizedBox(width: AppTheme.gridGap),
              _RatioButton(
                label: '×2',
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _adjustedBpm = (bpm * 2).clamp(30.0, 300.0));
                },
              ),
              const SizedBox(width: AppTheme.gridGap),
              Material(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  onTap: _saveToVault,
                  child: Tooltip(
                    message: 'Save to Vault',
                    child: Container(
                      width: AppTheme.controlHeight,
                      height: AppTheme.controlHeight,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: const Icon(
                        Icons.bookmark_add_outlined,
                        size: 20,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.gridGap),
              Expanded(
                child: SizedBox(
                  height: AppTheme.controlHeight,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.textPrimary,
                      foregroundColor: AppTheme.bgScaffold,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                      ),
                    ),
                    onPressed: _sendToLab,
                    child: const Text(
                      'Send to Lab',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpecCell extends StatelessWidget {
  const _SpecCell(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InsetBox(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      borderRadius: 12,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.caption.copyWith(fontSize: 10)),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.monoReadout.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _RatioButton extends StatelessWidget {
  const _RatioButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.bgElevated,
      borderRadius: BorderRadius.circular(AppTheme.radiusControl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        onTap: onTap,
        child: Container(
          width: AppTheme.controlHeight,
          height: AppTheme.controlHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusControl),
            border: Border.all(color: AppTheme.border),
          ),
          child: Center(
            child: Text(label, style: AppTheme.monoReadout.copyWith(fontSize: 14)),
          ),
        ),
      ),
    );
  }
}

class _MinimalEnergyPainter extends CustomPainter {
  const _MinimalEnergyPainter({required this.bars});
  final List<double> bars;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    final midY = size.height / 2;
    final barCount = bars.length;
    final slotWidth = size.width / barCount;
    final barWidth = (slotWidth * 0.56).clamp(1.5, 5.0);
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < barCount; i++) {
      final norm = bars[i].clamp(0.08, 1.0);
      final h = norm * (size.height * 0.9);
      final x = i * slotWidth + (slotWidth - barWidth) / 2;
      final y = midY - h / 2;

      paint.color = Color.lerp(
        AppTheme.textMuted,
        AppTheme.textPrimary,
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
  bool shouldRepaint(covariant _MinimalEnergyPainter oldDelegate) {
    return oldDelegate.bars != bars;
  }
}
