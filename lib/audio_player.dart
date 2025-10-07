import 'package:audioplayers/audioplayers.dart';

class BackgroundMusicPlayer {
  static final AudioPlayer _player = AudioPlayer();
    static final AudioPlayer _sfxPlayer = AudioPlayer();
        static final AudioPlayer _sfxPlayer2 = AudioPlayer();



  static Future<void> play() async {
    await _player.setReleaseMode(ReleaseMode.loop); // Loop the music
    await _player.play(AssetSource('music/bg.mp3'));
  }

   static Future<void> shoot() async {
    
    await _sfxPlayer.play(AssetSource('music/shoot.mp3'));
  }

  static Future<void> merge() async {
        await _sfxPlayer2.play(AssetSource('music/merge.mp3'));

  }

  static Future<void> stop() async {
    await _player.stop();
  }

  
  

  static Future<void> pause() async {
    await _player.pause();
  }

  static Future<void> resume() async {
    await _player.resume();
  }
}
