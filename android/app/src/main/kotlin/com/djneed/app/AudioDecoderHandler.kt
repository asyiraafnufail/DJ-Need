package com.djneed.app

import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.nio.ByteOrder
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.math.PI
import kotlin.math.max
import kotlin.math.sqrt

class AudioDecoderHandler : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private val cancelled = AtomicBoolean(false)
    private var eventSink: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "readMetadata" -> {
                val path = call.argument<String>("path")
                if (path.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Missing audio file path", null)
                    return
                }
                executor.execute {
                    try {
                        val metadata = extractMetadata(path)
                        mainHandler.post { result.success(metadata) }
                    } catch (e: Exception) {
                        mainHandler.post { result.error("METADATA_ERROR", e.message, null) }
                    }
                }
            }

            "analyzeFile" -> {
                val path = call.argument<String>("path")
                val targetSampleRate = call.argument<Int>("targetSampleRate") ?: 11025
                if (path.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Missing audio file path", null)
                    return
                }
                cancelled.set(false)
                executor.execute {
                    try {
                        val decodeResult = decodeToOnsetEnvelope(path, targetSampleRate)
                        if (decodeResult == null) {
                            emitProgress(0.0, "cancelled")
                            mainHandler.post {
                                result.error("CANCELLED", "Audio analysis cancelled", null)
                            }
                        } else {
                            emitProgress(1.0, "completed")
                            mainHandler.post { result.success(decodeResult) }
                        }
                    } catch (e: Exception) {
                        emitProgress(0.0, "error")
                        mainHandler.post { result.error("DECODE_ERROR", e.message, null) }
                    }
                }
            }

            "cancelAnalysis" -> {
                cancelled.set(true)
                result.success(true)
            }

            else -> result.notImplemented()
        }
    }

    private fun emitProgress(progress: Double, stage: String) {
        mainHandler.post {
            eventSink?.success(
                mapOf(
                    "progress" to progress.coerceIn(0.0, 1.0),
                    "stage" to stage
                )
            )
        }
    }

    private fun extractMetadata(path: String): Map<String, Any?> {
        val file = File(path)
        val fileSizeBytes = if (file.exists()) file.length() else 0L

        val retriever = MediaMetadataRetriever()
        var title: String? = null
        var artist: String? = null
        var bitrateKbps: Int? = null
        var durationMs = 0L
        var coverArtBytes: ByteArray? = null

        try {
            retriever.setDataSource(path)
            title = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_TITLE)
            artist = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_ARTIST)
            val bitrateStr = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_BITRATE)
            bitrateKbps = bitrateStr?.toIntOrNull()?.let { it / 1000 }
            val durationStr = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
            durationMs = durationStr?.toLongOrNull() ?: 0L
            coverArtBytes = retriever.embeddedPicture
        } finally {
            retriever.release()
        }

        val extractor = MediaExtractor()
        var codec = "unknown"
        var sampleRate = 44100
        var channels = 2

        try {
            extractor.setDataSource(path)
            val audioTrackIndex = findAudioTrackIndex(extractor)
            if (audioTrackIndex >= 0) {
                val format = extractor.getTrackFormat(audioTrackIndex)
                val mime = format.getString(MediaFormat.KEY_MIME) ?: "audio/unknown"
                codec = mimeToCodecLabel(mime, path)
                if (format.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
                    sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                }
                if (format.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
                    channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                }
                if (durationMs <= 0L && format.containsKey(MediaFormat.KEY_DURATION)) {
                    durationMs = format.getLong(MediaFormat.KEY_DURATION) / 1000L
                }
            }
        } finally {
            extractor.release()
        }

        return mapOf(
            "title" to title,
            "artist" to artist,
            "codec" to codec,
            "bitrateKbps" to bitrateKbps,
            "sampleRate" to sampleRate,
            "channels" to channels,
            "durationMs" to durationMs,
            "fileSizeBytes" to fileSizeBytes,
            "coverArtBytes" to coverArtBytes
        )
    }

    private fun decodeToOnsetEnvelope(
        path: String,
        targetSampleRate: Int
    ): Map<String, Any>? {
        val extractor = MediaExtractor()
        var codec: MediaCodec? = null
        val envelopeRateHz = 100.0
        val onsetEnvelope = ArrayList<Float>(30000)

        try {
            extractor.setDataSource(path)
            val trackIndex = findAudioTrackIndex(extractor)
            if (trackIndex < 0) {
                throw IllegalArgumentException("No audio track found in file")
            }

            extractor.selectTrack(trackIndex)
            val format = extractor.getTrackFormat(trackIndex)
            val mime = format.getString(MediaFormat.KEY_MIME)
                ?: throw IllegalArgumentException("Missing audio MIME type")
            val durationUs = if (format.containsKey(MediaFormat.KEY_DURATION)) {
                format.getLong(MediaFormat.KEY_DURATION)
            } else {
                0L
            }

            var sourceSampleRate = if (format.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
                format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            } else {
                44100
            }
            var sourceChannels = if (format.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
                format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            } else {
                2
            }

            codec = MediaCodec.createDecoderByType(mime)
            codec.configure(format, null, null, 0)
            codec.start()

            val bufferInfo = MediaCodec.BufferInfo()
            var inputDone = false
            var outputDone = false

            // 1-pole low-pass filter (~200 Hz) + ~10ms hop RMS energy + half-wave flux
            val cutoffHz = 200.0
            var lpAlpha = computeLowPassAlpha(targetSampleRate, cutoffHz)
            var lpState = 0.0
            var prevEnergy = 0.0
            var hopSumSq = 0.0
            var hopCount = 0
            var hopSize = max(1, (targetSampleRate / envelopeRateHz).toInt())
            var resamplePhase = 0.0
            var lastReportedProgress = -1.0

            emitProgress(0.0, "decoding")

            while (!outputDone) {
                if (cancelled.get()) {
                    return null
                }

                if (!inputDone) {
                    val inputIndex = codec.dequeueInputBuffer(10_000L)
                    if (inputIndex >= 0) {
                        val inputBuffer = codec.getInputBuffer(inputIndex)
                        if (inputBuffer != null) {
                            val sampleSize = extractor.readSampleData(inputBuffer, 0)
                            if (sampleSize < 0) {
                                codec.queueInputBuffer(
                                    inputIndex,
                                    0,
                                    0,
                                    0L,
                                    MediaCodec.BUFFER_FLAG_END_OF_STREAM
                                )
                                inputDone = true
                            } else {
                                codec.queueInputBuffer(
                                    inputIndex,
                                    0,
                                    sampleSize,
                                    extractor.sampleTime,
                                    0
                                )
                                extractor.advance()
                            }
                        }
                    }
                }

                val outputIndex = codec.dequeueOutputBuffer(bufferInfo, 10_000L)
                when {
                    outputIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        val outFormat = codec.outputFormat
                        if (outFormat.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
                            sourceSampleRate = outFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                        }
                        if (outFormat.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
                            sourceChannels = outFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                        }
                        lpAlpha = computeLowPassAlpha(targetSampleRate, cutoffHz)
                        hopSize = max(1, (targetSampleRate / envelopeRateHz).toInt())
                    }

                    outputIndex >= 0 -> {
                        val outputBuffer = codec.getOutputBuffer(outputIndex)
                        if (outputBuffer != null && bufferInfo.size > 0) {
                            outputBuffer.position(bufferInfo.offset)
                            outputBuffer.limit(bufferInfo.offset + bufferInfo.size)
                            val shortBuf = outputBuffer.order(ByteOrder.LITTLE_ENDIAN).asShortBuffer()
                            val totalSamples = shortBuf.remaining()
                            val frames = totalSamples / max(1, sourceChannels)
                            val step = sourceSampleRate.toDouble() / targetSampleRate.toDouble()

                            var f = 0
                            while (f < frames) {
                                var mono = 0.0
                                val base = f * sourceChannels
                                for (ch in 0 until sourceChannels) {
                                    mono += shortBuf.get(base + ch) / 32768.0
                                }
                                mono /= max(1, sourceChannels)

                                // Simple decimation toward targetSampleRate
                                resamplePhase += 1.0
                                if (resamplePhase >= step) {
                                    resamplePhase -= step
                                    lpState += lpAlpha * (mono - lpState)
                                    hopSumSq += lpState * lpState
                                    hopCount++
                                    if (hopCount >= hopSize) {
                                        val rms = sqrt(hopSumSq / hopCount)
                                        val flux = max(0.0, rms - prevEnergy)
                                        onsetEnvelope.add(flux.toFloat())
                                        prevEnergy = rms
                                        hopSumSq = 0.0
                                        hopCount = 0
                                    }
                                }
                                f++
                            }
                        }

                        codec.releaseOutputBuffer(outputIndex, false)

                        if (durationUs > 0L) {
                            val progress = (bufferInfo.presentationTimeUs.toDouble() / durationUs.toDouble())
                                .coerceIn(0.0, 0.99)
                            if (progress - lastReportedProgress >= 0.02) {
                                lastReportedProgress = progress
                                emitProgress(progress, "decoding")
                            }
                        }

                        if ((bufferInfo.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                            outputDone = true
                        }
                    }
                }
            }

            if (hopCount > 0) {
                val rms = sqrt(hopSumSq / hopCount)
                val flux = max(0.0, rms - prevEnergy)
                onsetEnvelope.add(flux.toFloat())
            }

            val envArray = FloatArray(onsetEnvelope.size)
            for (i in onsetEnvelope.indices) {
                envArray[i] = onsetEnvelope[i]
            }

            return mapOf(
                "durationMs" to (durationUs / 1000L),
                "sampleRate" to targetSampleRate,
                "onsetEnvelope" to envArray,
                "envelopeRateHz" to envelopeRateHz
            )
        } finally {
            try {
                codec?.stop()
                codec?.release()
            } catch (_: Exception) {
            }
            extractor.release()
        }
    }

    private fun computeLowPassAlpha(sampleRate: Int, cutoffHz: Double): Double {
        val rc = 1.0 / (2.0 * PI * cutoffHz)
        val dt = 1.0 / sampleRate.toDouble()
        return dt / (rc + dt)
    }

    private fun findAudioTrackIndex(extractor: MediaExtractor): Int {
        for (i in 0 until extractor.trackCount) {
            val mime = extractor.getTrackFormat(i).getString(MediaFormat.KEY_MIME) ?: continue
            if (mime.startsWith("audio/")) return i
        }
        return -1
    }

    private fun mimeToCodecLabel(mime: String, path: String): String {
        val lower = mime.lowercase()
        return when {
            lower.contains("flac") -> "FLAC"
            lower.contains("mpeg") -> "MP3"
            lower.contains("mp4a") -> "AAC/M4A"
            lower.contains("raw") || path.lowercase().endsWith(".wav") -> "WAV/PCM"
            lower.contains("alac") -> "ALAC"
            else -> mime.substringAfter('/').uppercase()
        }
    }
}
