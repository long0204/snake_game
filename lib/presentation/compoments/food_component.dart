import 'package:flame/components.dart';

class FoodComponent extends SpriteComponent with HasGameRef {
  @override
  Future<void> onLoad() async {
    sprite = await gameRef.loadSprite('apple.png');
    anchor = Anchor.center;
  }
}