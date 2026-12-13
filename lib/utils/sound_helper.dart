import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class SoundHelper {
  static const double _bgmVolume = 0.45;
  static const double _sfxVolume = 1.0;

  static final AudioPlayer _player = AudioPlayer();
  static final AudioPlayer _musicPlayer = AudioPlayer();
  static bool isMuted = false;
  static String? _activeTrack;
  static String? _desiredTrack;
  static bool _desiredLoop = true;
  static Future<void> _musicQueue = Future<void>.value();
  static bool _audioContextInitialized = false;

  static final AudioContext _bgmAudioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: {
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

  static final AudioContext _sfxAudioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: {
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

  static Future<void> _ensureAudioContext() async {
    if (_audioContextInitialized) return;
    _audioContextInitialized = true;
    try {
      await _musicPlayer.setAudioContext(_bgmAudioContext);
      await _musicPlayer.setVolume(_bgmVolume);
    } catch (_) {}
    try {
      await _player.setAudioContext(_sfxAudioContext);
      await _player.setVolume(_sfxVolume);
    } catch (_) {}
  }

  static Future<void> playIntro() => _playTrack('intro.mp3', loop: true);

  static Future<void> playInGame() =>
      _playTrack('inGame.mp3', loop: true, resetIfSame: true);

  static Future<void> playLost() => _playResult('lost.mp3');
  static Future<void> playVictory() => _playResult('win.mp3');

  static Future<void> stopMusic() async {
    _musicQueue = _musicQueue.then((_) async {
      try {
        await _musicPlayer.stop();
        _activeTrack = null;
      } catch (_) {}
    });
    await _musicQueue;
  }

  static Future<void> _playResult(String asset) async {
    await _playTrack(asset, loop: false, resetIfSame: true);
  }

  static Future<void> _playTrack(
    String asset, {
    bool loop = true,
    bool resetIfSame = false,
  }) async {
    _desiredTrack = asset;
    _desiredLoop = loop;
    await _ensureAudioContext();
    _musicQueue = _musicQueue.then((_) async {
      if (isMuted) {
        try {
          await _musicPlayer.stop();
          _activeTrack = null;
        } catch (_) {}
        return;
      }
      if (!resetIfSame &&
          _activeTrack == asset &&
          _musicPlayer.state == PlayerState.playing) {
        return;
      }
      try {
        await _musicPlayer.release();
        _activeTrack = null;
        if (isMuted) return;
        await _musicPlayer.setReleaseMode(
            loop ? ReleaseMode.loop : ReleaseMode.stop);
        await _musicPlayer.setVolume(_bgmVolume);
        if (isMuted) return;
        await _musicPlayer.play(
          AssetSource('audio/$asset'),
          volume: _bgmVolume,
        );
        _activeTrack = asset;
      } catch (_) {}
    });
    return _musicQueue;
  }

  // Cache audio base64 agar tidak perlu hitung ulang tiap diklik
  static final Map<String, String> _soundCache = {};

  static bool toggleMute() {
    isMuted = !isMuted;
    if (isMuted) {
      HapticFeedback.lightImpact();
      stopMusic();
      _stopSfx();
    } else {
      playClick();
      if (_desiredTrack != null && _desiredLoop) {
        _playTrack(_desiredTrack!, loop: _desiredLoop);
      }
    }
    return isMuted;
  }

  static Future<void> _stopSfx() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  /// Suara klik tombol standar (pop lembut) + getar ringan
  static Future<void> playClick() async {
    HapticFeedback.lightImpact();
    await _playTone('click', [
      _Note(freq: 520, durationMs: 45, volume: 0.12),
      _Note(freq: 780, durationMs: 55, volume: 0.12),
    ]);
  }

  /// Suara kilau manik-manik saat kartu kata tanya ditekan + getar ringan
  static Future<void> playSparkle() async {
    HapticFeedback.lightImpact();
    await _playTone('sparkle', [
      _Note(freq: 880, durationMs: 55, volume: 0.12),
      _Note(freq: 1174, durationMs: 60, volume: 0.12),
      _Note(freq: 1568, durationMs: 90, volume: 0.12),
    ]);
  }

  /// Suara jawaban benar (ting-tong ceria) - TANPA EFEK GETAR
  static Future<void> playCorrect() async {
    await _playTone('correct', [
      _Note(freq: 587.33, durationMs: 90, volume: 0.12), // D5
      _Note(freq: 880.00, durationMs: 180, volume: 0.12), // A5
    ]);
  }

  /// Suara jawaban salah / waktu habis (nada rendah + efek getar sedang)
  static Future<void> playWrong() async {
    HapticFeedback.mediumImpact();
    await _playTone('wrong', [
      _Note(freq: 240, durationMs: 120, volume: 0.12),
      _Note(freq: 175, durationMs: 200, volume: 0.12),
    ]);
  }

  /// Suara selesai game / menang
  static Future<void> playWin() async {
    await _playTone('win', [
      _Note(freq: 523.25, durationMs: 90, volume: 0.28), // C5
      _Note(freq: 659.25, durationMs: 90, volume: 0.28), // E5
      _Note(freq: 783.99, durationMs: 90, volume: 0.28), // G5
      _Note(freq: 1046.50, durationMs: 240, volume: 0.35), // C6
    ]);
  }

  static Future<void> _playTone(String key, List<_Note> notes) async {
    if (isMuted) return;
    try {
      await _ensureAudioContext();
      final dataUri = _soundCache.putIfAbsent(key, () {
        final wavBytes = _generateWavBytes(notes);
        return 'data:audio/wav;base64,${base64Encode(wavBytes)}';
      });

      await _player.stop();
      await _player.play(UrlSource(dataUri), volume: _sfxVolume);
    } catch (_) {
      // Abaikan jika browser memblokir autoplay sebelum interaksi user
    }
  }

  /// Membuat data audio format WAV 16-bit mono secara dinamis di memori
  static Uint8List _generateWavBytes(List<_Note> notes) {
    const int sampleRate = 22050;
    final List<int> pcmSamples = [];

    for (final note in notes) {
      final int numSamples = (sampleRate * note.durationMs / 1000).round();
      for (int i = 0; i < numSamples; i++) {
        final double t = i / sampleRate;
        final double progress = i / numSamples;
        // Fade-out halus di ujung nada agar tidak bunyi "krek"
        final double envelope = math.sin(progress * math.pi).clamp(0.0, 1.0);
        final double sample =
            math.sin(2 * math.pi * note.freq * t) * note.volume * envelope;
        final int intSample = (sample * 32767).round().clamp(-32768, 32767);
        pcmSamples.add(intSample & 0xFF);
        pcmSamples.add((intSample >> 8) & 0xFF);
      }
    }

    final int dataSize = pcmSamples.length;
    final int fileSize = 36 + dataSize;
    final ByteData header = ByteData(44);

    // RIFF header
    header.setUint32(0, 0x52494646, Endian.big); // "RIFF"
    header.setUint32(4, fileSize, Endian.little);
    header.setUint32(8, 0x57415645, Endian.big); // "WAVE"
    // fmt subchunk
    header.setUint32(12, 0x666D7420, Endian.big); // "fmt "
    header.setUint32(16, 16, Endian.little); // PCM
    header.setUint16(20, 1, Endian.little); // Linear quantization
    header.setUint16(22, 1, Endian.little); // Mono
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    header.setUint16(32, 2, Endian.little); // Block align
    header.setUint16(34, 16, Endian.little); // Bits per sample
    // data subchunk
    header.setUint32(36, 0x64617461, Endian.big); // "data"
    header.setUint32(40, dataSize, Endian.little);

    final Uint8List wav = Uint8List(44 + dataSize);
    wav.setRange(0, 44, header.buffer.asUint8List());
    wav.setRange(44, 44 + dataSize, pcmSamples);
    return wav;
  }
}

class _Note {
  final double freq;
  final int durationMs;
  final double volume;

  const _Note({
    required this.freq,
    required this.durationMs,
    this.volume = 0.25,
  });
}