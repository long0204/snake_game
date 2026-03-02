import 'package:snake_game/data/domain/entities/position.dart';

enum Direction { up, down, left, right }

class SnakeGameLogic {
  final int rows, cols;

  SnakeGameLogic(this.rows, this.cols);

  Position move(Position head, Direction dir) {
    switch (dir) {
      case Direction.up: return Position(head.x, (head.y - 1 + rows) % rows);
      case Direction.down: return Position(head.x, (head.y + 1) % rows);
      case Direction.left: return Position((head.x - 1 + cols) % cols, head.y);
      case Direction.right: return Position((head.x + 1) % cols, head.y);
    }
  }
}