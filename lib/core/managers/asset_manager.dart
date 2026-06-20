import 'package:flame/cache.dart';
import 'package:flame_audio/flame_audio.dart';

class AssetManager {
  final Images _images;

  AssetManager({Images? images}) : _images = images ?? Images();

  Future<void> loadAll() async {
    await loadImages();
    await loadAudio();
  }

  Future<void> loadImages() async {}

  Future<void> loadAudio() async {}

  Future<void> preloadImage(String path) => _images.load(path);

  Future<void> playSfx(String path) => FlameAudio.play(path);

  Future<void> playBgm(String path) => FlameAudio.bgm.play(path);
}
