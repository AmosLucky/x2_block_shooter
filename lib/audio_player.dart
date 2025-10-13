import 'package:audioplayers/audioplayers.dart';

class BackgroundMusicPlayer {
  static final _bg = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
  static bool soundEnabled = true;

  static Future<void> play() async {
    if (!soundEnabled) return;
    await _bg.play(AssetSource('music/bg.mp3'));
  }

  static Future<void> pause() async {
    await _bg.pause();
  }

  static Future<void> resume() async {
    if (!soundEnabled) return;
    await _bg.resume();
  }

  static Future<void> stop() async {
    await _bg.stop();
  }

  static Future<void> shoot() async {
    if (!soundEnabled) return;
    final player = AudioPlayer();
    await player.play(AssetSource('music/shoot.mp3'));
  }

  static Future<void> merge() async {
    if (!soundEnabled) return;
    final player = AudioPlayer();
    await player.play(AssetSource('music/merge.mp3'));
  }

  static Future<void> pauseSound() async {
    if (!soundEnabled) return;
    final player = AudioPlayer();
    await player.play(AssetSource('music/pause.mp3'));
  }

  static Future<void> resumeSound() async {
    if (!soundEnabled) return;
    final player = AudioPlayer();
    await player.play(AssetSource('music/resume.mp3'));
  }

  static void toggleSound(bool enable) {
    soundEnabled = enable;
  }
}
