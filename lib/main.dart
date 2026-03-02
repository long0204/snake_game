import 'dart:io';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:snake_game/presentation/flame/snake_game_flame.dart';
import 'data/domain/entities/snake_business_logic.dart';

void main() {
  final snakeLogic = SnakeGameLogic(20, 20);
  final myGame = SnakeGameFlame(snakeLogic);

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              ValueListenableBuilder<List<String>>(
                valueListenable: myGame.activeOverlaysNotifier,
                builder: (context, activeOverlays, child) {
                  bool isPlaying = !activeOverlays.contains('MainMenu');

                  if (!isPlaying) {
                    return const SizedBox.shrink();
                  }

                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    color: Colors.grey[900],
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('MÀN: ${myGame.currentLevel}',
                            style: const TextStyle(fontSize: 22, color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                        Text('ĐIỂM: ${myGame.score}/5',
                            style: const TextStyle(fontSize: 22, color: Colors.yellowAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  );
                },
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(border: Border.all(color: Colors.green, width: 3)),
                      child: GameWidget(
                        game: myGame,
                        initialActiveOverlays: const ['MainMenu'],
                        overlayBuilderMap: {
                          'MainMenu': (context, SnakeGameFlame game) => _buildMenu(game, "SNAKE GAME", "BẮT ĐẦU"),
                          'GameOver': (context, SnakeGameFlame game) => _buildMenu(game, "GAME OVER", "THỬ LẠI"),
                          'Victory': (context, SnakeGameFlame game) => _buildMenu(game, "VICTORY!", "CHƠI LẠI"),
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50), // Khoảng trống dưới cho cân đối
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _buildMenu(SnakeGameFlame game, String title, String btnText) {
  return Container(
    color: Colors.black87,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 40,
                  color: title == "GAME OVER" ? Colors.red : (title == "VICTORY!" ? Colors.yellow : Colors.white),
                  fontWeight: FontWeight.bold
              )
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              // Khi ấn Bắt đầu / Thử lại / Chơi lại
              game.overlays.clear(); // Xóa sạch các menu đang hiện
              game.setupLevel(1);    // Gọi hàm setup để bắt đầu lại từ màn 1
            },
            child: Text(btnText),
          ),
          if (title != "SNAKE GAME")
            ElevatedButton(
                onPressed: () {
                  game.overlays.clear();
                  game.overlays.add('MainMenu'); // Hiện lại menu chính
                  game.pauseEngine();           // Dừng game khi về menu
                },
                child: const Text("VỀ MÀN HÌNH CHÍNH")
            ),
          ElevatedButton(onPressed: () => exit(0), child: const Text("THOÁT")),
        ],
      ),
    ),
  );
}