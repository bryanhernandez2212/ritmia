import 'dart:typed_data';
import 'dart:math';

/// Generates a short sine-wave click as raw WAV bytes.
/// [frequency] in Hz, [durationMs] in milliseconds, [sampleRate] in Hz.
Uint8List generateClickWav({
  double frequency = 1000,
  int durationMs = 40,
  int sampleRate = 44100,
}) {
  final numSamples = (sampleRate * durationMs / 1000).round();
  final dataSize = numSamples * 2; // 16-bit = 2 bytes per sample

  final bytes = BytesBuilder();

  // RIFF header
  bytes.add(_ascii('RIFF'));
  bytes.add(_int32le(36 + dataSize));
  bytes.add(_ascii('WAVE'));

  // fmt chunk
  bytes.add(_ascii('fmt '));
  bytes.add(_int32le(16));   // sub-chunk size
  bytes.add(_int16le(1));    // PCM format
  bytes.add(_int16le(1));    // mono
  bytes.add(_int32le(sampleRate));
  bytes.add(_int32le(sampleRate * 2)); // byte rate
  bytes.add(_int16le(2));    // block align
  bytes.add(_int16le(16));   // bits per sample

  // data chunk
  bytes.add(_ascii('data'));
  bytes.add(_int32le(dataSize));

  // Sine wave with exponential decay envelope
  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    final envelope = exp(-t * 80); // fast decay
    final sample = (sin(2 * pi * frequency * t) * envelope * 32767).round().clamp(-32768, 32767);
    bytes.add(_int16le(sample));
  }

  return bytes.toBytes();
}

List<int> _ascii(String s) => s.codeUnits;

List<int> _int16le(int value) {
  final buf = ByteData(2);
  buf.setInt16(0, value, Endian.little);
  return buf.buffer.asUint8List();
}

List<int> _int32le(int value) {
  final buf = ByteData(4);
  buf.setInt32(0, value, Endian.little);
  return buf.buffer.asUint8List();
}
