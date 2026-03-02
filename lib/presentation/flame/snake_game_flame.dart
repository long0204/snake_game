import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import '../../data/domain/entities/position.dart';
import '../../data/domain/entities/snake_business_logic.dart';
import '../compoments/food_component.dart';
import '../compoments/snake_segment_component.dart';

class SnakeGameFlame extends FlameGame with PanDetector {
  final SnakeGameLogic logic;

  List<Position> snakePositions = [const Position(5, 5), const Position(6, 5)];
  Position foodPosition = const Position(10, 10);
  Direction direction = Direction.right;

  double moveTimer = 0;
  final double speed = 0.15;
  late double cellSize;
  int score = 0;
  int currentLevel = 1;
  List<Position> obstacles = [];
  late Sprite obstacleSprite;
  final ValueNotifier<List<String>> activeOverlaysNotifier = ValueNotifier(['MainMenu']);

  SnakeGameFlame(this.logic);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    cellSize = size.x / logic.cols;
    obstacleSprite = await loadSprite('grass_side.png');
    _refreshVisuals();
  }

  @override
  void update(double dt) {
    super.update(dt);
    moveTimer += dt;

    if (activeOverlaysNotifier.value.length != overlays.activeOverlays.length) {
      activeOverlaysNotifier.value = overlays.activeOverlays.toList();
    }

    double currentSpeed = max(0.05, 0.15 - (currentLevel * 0.02));
    if (moveTimer >= currentSpeed) {
      _moveSnake();
      moveTimer = 0;
    }
  }

  void _spawnFood() {
    Random random = Random();
    while (true) {
      Position newFood = Position(
        random.nextInt(logic.cols),
        random.nextInt(logic.rows),
      );
      if (!snakePositions.contains(newFood) && !obstacles.contains(newFood)) {
        foodPosition = newFood;
        break;
      }
    }
  }

  void setupLevel(int level) {
    currentLevel = level;
    score = 0;
    moveTimer = 0;
    direction = Direction.right;
    snakePositions = [const Position(5, 5), const Position(6, 5)];

    overlays.remove('MainMenu');
    overlays.remove('GameOver');
    overlays.remove('Victory');

    activeOverlaysNotifier.value = overlays.activeOverlays.toList();

    int obstacleCount = level == 1 ? 0 : (level - 1) * 8;

    obstacles.clear();
    Random random = Random();

    while (obstacles.length < obstacleCount) {
      Position newObstacle = Position(
        random.nextInt(logic.cols),
        random.nextInt(logic.rows),
      );

      bool isInvalid =
          snakePositions.contains(newObstacle) ||
          newObstacle == foodPosition ||
          obstacles.contains(newObstacle);

      if (!isInvalid) {
        obstacles.add(newObstacle);
      }
    }

    _spawnFood();
    _refreshVisuals();
    resumeEngine();
  }

  void _moveSnake() {
    final newHead = logic.move(snakePositions.last, direction);

    // Kiểm tra đụng thân HOẶC đụng chướng ngại vật
    if (snakePositions.contains(newHead) || obstacles.contains(newHead)) {
      _gameOver();
      return;
    }

    snakePositions.add(newHead);

    if (newHead == foodPosition) {
      score += 1;

      if (score >= 10) {
        _checkWinCondition();
      } else {
        _spawnFood();
      }
    } else {
      snakePositions.removeAt(0);
    }

    _refreshVisuals();
  }

  void _checkWinCondition() {
    if (currentLevel >= 20) {
      pauseEngine();
      overlays.add('Victory');
    } else {
      setupLevel(currentLevel + 1);
    }
  }

  void _gameOver() {
    pauseEngine();
    overlays.add('GameOver');
  }

  Future<void> _refreshVisuals() async {
    children.whereType<SnakeSegmentComponent>().forEach(
      (c) => c.removeFromParent(),
    );
    children.whereType<FoodComponent>().forEach((c) => c.removeFromParent());
    children.whereType<SpriteComponent>().forEach((c) {
      if (c is! SnakeSegmentComponent && c is! FoodComponent)
        c.removeFromParent();
    });

    add(
      FoodComponent()
        ..size = Vector2.all(cellSize * 0.8)
        ..position = Vector2(
          foodPosition.x * cellSize + cellSize / 2,
          foodPosition.y * cellSize + cellSize / 2,
        ),
    );

    for (var p in obstacles) {
      add(
        SpriteComponent()
          ..sprite = obstacleSprite
          ..size = Vector2.all(cellSize)
          ..position = Vector2(p.x * cellSize, p.y * cellSize),
      );
    }

    for (int i = 0; i < snakePositions.length; i++) {
      Position current = snakePositions[i];
      SegmentType type = SegmentType.body;
      String? curveImg;
      Direction segDir = direction;

      if (i == snakePositions.length - 1) {
        type = SegmentType.head;
      } else if (i == 0) {
        type = SegmentType.tail;
        segDir = _getDir(current, snakePositions[i + 1]);
      } else {
        // Logic khúc cua
        Position prev = snakePositions[i - 1];
        Position next = snakePositions[i + 1];
        curveImg = _determineCurve(prev, current, next);
        if (curveImg != null) type = SegmentType.curve;
        segDir = _getDir(prev, current);
      }

      add(
        SnakeSegmentComponent(
            type: type,
            direction: segDir,
            curveImage: curveImg,
          )
          ..size = Vector2.all(cellSize)
          ..position = Vector2(
            current.x * cellSize + cellSize / 2,
            current.y * cellSize + cellSize / 2,
          ),
      );
    }
  }

  Direction _getDir(Position from, Position to) {
    if (to.x > from.x || (from.x == logic.cols - 1 && to.x == 0))
      return Direction.right;
    if (to.x < from.x || (from.x == 0 && to.x == logic.cols - 1))
      return Direction.left;
    if (to.y > from.y || (from.y == logic.rows - 1 && to.y == 0))
      return Direction.down;
    return Direction.up;
  }

  String? _determineCurve(Position p, Position c, Position n) {
    Direction d1 = _getDir(p, c);
    Direction d2 = _getDir(c, n);

    if (d1 == d2) return null;

    if ((d1 == Direction.right && d2 == Direction.up) ||
        (d1 == Direction.down && d2 == Direction.left))
      return 'leftdown.png';
    if ((d1 == Direction.right && d2 == Direction.down) ||
        (d1 == Direction.up && d2 == Direction.left))
      return 'leftup.png';
    if ((d1 == Direction.left && d2 == Direction.up) ||
        (d1 == Direction.down && d2 == Direction.right))
      return 'rightdown.png';
    if ((d1 == Direction.left && d2 == Direction.down) ||
        (d1 == Direction.up && d2 == Direction.right))
      return 'rightup.png';

    return null;
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    final delta = info.delta.global;
    if (delta.y.abs() > delta.x.abs()) {
      if (delta.y > 0 && direction != Direction.up)
        direction = Direction.down;
      else if (delta.y < 0 && direction != Direction.down)
        direction = Direction.up;
    } else {
      if (delta.x > 0 && direction != Direction.left)
        direction = Direction.right;
      else if (delta.x < 0 && direction != Direction.right)
        direction = Direction.left;
    }
  }
}
