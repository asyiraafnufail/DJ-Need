import AVFoundation
import CoreMedia
import Flutter
import Foundation

final class AudioDecoderHandler: NSObject, FlutterStreamHandler {
  private let queue = DispatchQueue(label: "com.djneed.app.decoder", qos: .userInitiated)
  private let cancelLock = NSLock()
  private var isCancelled = false
  private var eventSink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    self.eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "readMetadata":
      guard let args = call.arguments as? [String: Any],
            let path = args["path"] as? String, !path.isEmpty else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing audio file path", details: nil))
        return
      }
      queue.async { [weak self] in
        guard let self = self else { return }
        do {
          let meta = try self.extractMetadata(path: path)
          DispatchQueue.main.async { result(meta) }
        } catch {
          DispatchQueue.main.async {
            result(FlutterError(code: "METADATA_ERROR", message: error.localizedDescription, details: nil))
          }
        }
      }

    case "analyzeFile":
      guard let args = call.arguments as? [String: Any],
            let path = args["path"] as? String, !path.isEmpty else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing audio file path", details: nil))
        return
      }
      let targetSampleRate = (args["targetSampleRate"] as? Int) ?? 11025
      setCancelled(false)
      queue.async { [weak self] in
        guard let self = self else { return }
        do {
          if let output = try self.decodeToOnsetEnvelope(path: path, targetSampleRate: targetSampleRate) {
            self.emitProgress(progress: 1.0, stage: "completed")
            DispatchQueue.main.async { result(output) }
          } else {
            self.emitProgress(progress: 0.0, stage: "cancelled")
            DispatchQueue.main.async {
              result(FlutterError(code: "CANCELLED", message: "Audio analysis cancelled", details: nil))
            }
          }
        } catch {
          self.emitProgress(progress: 0.0, stage: "error")
          DispatchQueue.main.async {
            result(FlutterError(code: "DECODE_ERROR", message: error.localizedDescription, details: nil))
          }
        }
      }

    case "cancelAnalysis":
      setCancelled(true)
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func setCancelled(_ value: Bool) {
    cancelLock.lock()
    isCancelled = value
    cancelLock.unlock()
  }

  private func checkCancelled() -> Bool {
    cancelLock.lock()
    let val = isCancelled
    cancelLock.unlock()
    return val
  }

  private func emitProgress(progress: Double, stage: String) {
    let clamped = min(1.0, max(0.0, progress))
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?([
        "progress": clamped,
        "stage": stage
      ])
    }
  }

  /// Copies a potentially security-scoped file URL into `tmp` and returns the temp URL.
  private func copyToTempFile(sourcePath: String) throws -> URL {
    let sourceURL = URL(fileURLWithPath: sourcePath)
    let didAccess = sourceURL.startAccessingSecurityScopedResource()
    defer {
      if didAccess {
        sourceURL.stopAccessingSecurityScopedResource()
      }
    }

    let ext = sourceURL.pathExtension.isEmpty ? "audio" : sourceURL.pathExtension
    let tempURL = FileManager.default.temporaryDirectory
      .appendingPathComponent("djneed_\(UUID().uuidString).\(ext)")
    try FileManager.default.copyItem(at: sourceURL, to: tempURL)
    return tempURL
  }

  private func extractMetadata(path: String) throws -> [String: Any] {
    let tempURL = try copyToTempFile(sourcePath: path)
    defer {
      try? FileManager.default.removeItem(at: tempURL)
    }

    let attrs = try? FileManager.default.attributesOfItem(atPath: tempURL.path)
    let fileSizeBytes = (attrs?[.size] as? NSNumber)?.int64Value ?? 0

    let asset = AVURLAsset(url: tempURL)
    let durationSeconds = CMTimeGetSeconds(asset.duration)
    let durationMs = durationSeconds.isFinite ? Int64(durationSeconds * 1000.0) : 0

    var title: String?
    var artist: String?
    var coverArtBytes: FlutterStandardTypedData?

    for item in asset.commonMetadata {
      switch item.commonKey {
      case .commonKeyTitle:
        title = item.stringValue
      case .commonKeyArtist:
        artist = item.stringValue
      case .commonKeyArtwork:
        if let data = item.dataValue {
          coverArtBytes = FlutterStandardTypedData(bytes: data)
        }
      default:
        break
      }
    }

    var sampleRate = 44100
    var channels = 2
    var bitrateKbps: Int?

    if let audioFile = try? AVAudioFile(forReading: tempURL) {
      sampleRate = Int(audioFile.fileFormat.sampleRate.rounded())
      channels = Int(audioFile.fileFormat.channelCount)
    }

    if let audioTrack = asset.tracks(withMediaType: .audio).first {
      let bps = audioTrack.estimatedDataRate
      if bps > 0 {
        bitrateKbps = Int((bps / 1000.0).rounded())
      }
    }

    let codec = codecLabel(fromExtension: tempURL.pathExtension)

    return [
      "title": title ?? NSNull(),
      "artist": artist ?? NSNull(),
      "codec": codec,
      "bitrateKbps": bitrateKbps ?? NSNull(),
      "sampleRate": sampleRate,
      "channels": channels,
      "durationMs": durationMs,
      "fileSizeBytes": fileSizeBytes,
      "coverArtBytes": coverArtBytes ?? NSNull()
    ]
  }

  /// Reads audio strictly sequentially from frame 0 (never seeks `framePosition`),
  /// converts chunks to mono Float32 at `targetSampleRate`, computes a ~100 Hz
  /// low-band onset envelope, and discards raw PCM per chunk.
  private func decodeToOnsetEnvelope(path: String, targetSampleRate: Int) throws -> [String: Any]? {
    let tempURL = try copyToTempFile(sourcePath: path)
    defer {
      try? FileManager.default.removeItem(at: tempURL)
    }

    let audioFile = try AVAudioFile(forReading: tempURL)
    let sourceFormat = audioFile.processingFormat
    let totalFrames = audioFile.length
    let durationMs = sourceFormat.sampleRate > 0
      ? Int64((Double(totalFrames) / sourceFormat.sampleRate) * 1000.0)
      : 0

    guard let targetFormat = AVAudioFormat(
      commonFormat: .pcmFormatFloat32,
      sampleRate: Double(targetSampleRate),
      channels: 1,
      interleaved: false
    ) else {
      throw NSError(domain: "DJNeed", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid target audio format"])
    }

    guard let converter = AVAudioConverter(from: sourceFormat, to: targetFormat) else {
      throw NSError(domain: "DJNeed", code: -2, userInfo: [NSLocalizedDescriptionKey: "Unable to initialize AVAudioConverter"])
    }

    // Process in ~2-second sequential chunks
    let inputChunkFrames = AVAudioFrameCount(max(4096, sourceFormat.sampleRate * 2.0))
    let ratio = Double(targetSampleRate) / max(1.0, sourceFormat.sampleRate)
    let outputChunkCapacity = AVAudioFrameCount(max(1024, Double(inputChunkFrames) * ratio + 256))

    guard let inputBuffer = AVAudioPCMBuffer(pcmFormat: sourceFormat, frameCapacity: inputChunkFrames),
          let outputBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: outputChunkCapacity) else {
      throw NSError(domain: "DJNeed", code: -3, userInfo: [NSLocalizedDescriptionKey: "Unable to allocate PCM buffers"])
    }

    let envelopeRateHz = 100.0
    let hopSize = max(1, Int(Double(targetSampleRate) / envelopeRateHz))
    let cutoffHz = 200.0
    let rc = 1.0 / (2.0 * Double.pi * cutoffHz)
    let dt = 1.0 / Double(targetSampleRate)
    let lpAlpha = dt / (rc + dt)

    var lpState = 0.0
    var prevEnergy = 0.0
    var hopSumSq = 0.0
    var hopCount = 0
    var onsetEnvelope: [Float] = []
    onsetEnvelope.reserveCapacity(30000)

    var framesRead: AVAudioFramePosition = 0
    var lastReportedProgress = -1.0
    emitProgress(progress: 0.0, stage: "decoding")

    while framesRead < totalFrames {
      if checkCancelled() {
        return nil
      }

      inputBuffer.frameLength = 0
      try audioFile.read(into: inputBuffer, frameCount: inputChunkFrames)
      if inputBuffer.frameLength == 0 {
        break
      }
      framesRead += AVAudioFramePosition(inputBuffer.frameLength)

      outputBuffer.frameLength = 0
      var provided = false
      var convError: NSError?

      let status = converter.convert(to: outputBuffer, error: &convError) { _, outStatus in
        if provided {
          outStatus.pointee = .noDataNow
          return nil
        }
        provided = true
        outStatus.pointee = .haveData
        return inputBuffer
      }

      if status == .error, let err = convError {
        throw err
      }

      if let channelData = outputBuffer.floatChannelData?[0] {
        let count = Int(outputBuffer.frameLength)
        for i in 0..<count {
          let sample = Double(channelData[i])
          lpState += lpAlpha * (sample - lpState)
          hopSumSq += lpState * lpState
          hopCount += 1
          if hopCount >= hopSize {
            let rms = sqrt(hopSumSq / Double(hopCount))
            let flux = max(0.0, rms - prevEnergy)
            onsetEnvelope.append(Float(flux))
            prevEnergy = rms
            hopSumSq = 0.0
            hopCount = 0
          }
        }
      }

      if totalFrames > 0 {
        let progress = min(0.99, Double(framesRead) / Double(totalFrames))
        if progress - lastReportedProgress >= 0.02 {
          lastReportedProgress = progress
          emitProgress(progress: progress, stage: "decoding")
        }
      }
    }

    if hopCount > 0 {
      let rms = sqrt(hopSumSq / Double(hopCount))
      let flux = max(0.0, rms - prevEnergy)
      onsetEnvelope.append(Float(flux))
    }

    let floatData = onsetEnvelope.withUnsafeBufferPointer { buffer in
      Data(buffer: buffer)
    }

    return [
      "durationMs": durationMs,
      "sampleRate": targetSampleRate,
      "onsetEnvelope": FlutterStandardTypedData(float32: floatData),
      "envelopeRateHz": envelopeRateHz
    ]
  }

  private func codecLabel(fromExtension ext: String) -> String {
    switch ext.lowercased() {
    case "mp3": return "MP3"
    case "wav": return "WAV/PCM"
    case "flac": return "FLAC"
    case "m4a", "aac": return "AAC/M4A"
    case "alac": return "ALAC"
    default: return ext.uppercased()
    }
  }
}
