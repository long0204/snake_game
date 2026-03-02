import 'package:flame/components.dart';
import '../../data/domain/entities/snake_business_logic.dart';

enum SegmentType { head, body, tail, curve }

class SnakeSegmentComponent extends SpriteComponent with HasGameRef {
  final SegmentType type;
  final Direction direction;
  final String? curveImage; // Dùng cho các đoạn cua như leftup, rightdown...

  SnakeSegmentComponent({
    required this.type,
    required this.direction,
    this.curveImage,
  });

  @override
  Future<void> onLoad() async {
    String imageName = 'body.png';
    if (type == SegmentType.head) imageName = 'head1.png';
    else if (type == SegmentType.tail) imageName = 'tail.png';
    else if (type == SegmentType.curve) imageName = curveImage!;

    sprite = await gameRef.loadSprite(imageName);
    anchor = Anchor.center;

    if (type != SegmentType.curve) {
      if (direction == Direction.down) angle = 0;
      if (direction == Direction.up) angle = 3.14159; // 180 độ
      if (direction == Direction.right) angle = -1.5708; // -90 độ
      if (direction == Direction.left) angle = 1.5708;  // 90 độ
    } else {
      angle = 0;
    }
  }

  void _applyRotation() {
    if (direction == Direction.up) angle = 0;
    if (direction == Direction.down) angle = 3.14159;
    if (direction == Direction.left) angle = -1.5708;
    if (direction == Direction.right) angle = 1.5708; // 90 độ
  }
}