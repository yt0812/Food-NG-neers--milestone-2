import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class GardenGame extends FlameGame {
  // retrieving flower and tree count from firestore
  final int flowerCount;
  final int treeCount;

  GardenGame({
    required this.flowerCount,
    required this.treeCount,
  });

  late final Sprite _flowerSprite;
  late final Sprite _treeSprite;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    _flowerSprite = await loadSprite('sunflower.png');
    _treeSprite = await loadSprite('apple_tree.png');

    debugPrint("Flame Engine Initialized: Loaded sunflower.png and apple_tree.png");

    _buildGarden();
  }

  void _buildGarden() {
    final double canvasWidth = size.x;
    final double canvasHeight = size.y;

    //trees
    int treeColumns = 3; //number of trees in a row
    for (int i = 0; i < treeCount; i++) {
      int col = i % treeColumns;
      int row = i ~/ treeColumns;

      final treeComponent = SpriteComponent(
        sprite: _treeSprite, 
        size: Vector2(80, 80),
        position: Vector2(
          // Random scatter layout 
          (canvasWidth / (treeColumns + 1)) * (col + 1),
          (canvasHeight * 0.2) + (row * 90),
        ),
        anchor: Anchor.bottomCenter,
        paint: Paint()..filterQuality = FilterQuality.none..isAntiAlias = false,
      );

      add(treeComponent);
    }

    //flowers
    int flowerColumns = 5;
    for (int i = 0; i < flowerCount; i++) {
      int col = i % flowerColumns;
      int row = i ~/ flowerColumns;

      final flowerComponent = SpriteComponent(
        sprite: _flowerSprite, 
        size: Vector2(40, 40),
        position: Vector2(
          (canvasWidth / (flowerColumns + 1)) * (col + 1),
          (canvasHeight * 0.5) + (row * 60),
          ),
        anchor: Anchor.bottomCenter,
        paint: Paint()..filterQuality = FilterQuality.none..isAntiAlias = false,
      );
      add(flowerComponent);
    }
  }
  @override 
  Color backgroundColor() {
    return const Color(0xFF9EBF9F);
  }
}