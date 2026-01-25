enum ObstacleType { low, high, flying }

class Obstacle {
  Obstacle({
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0,
  });

  final ObstacleType type;
  double x;
  double y;
  double width;
  double height;
  double rotation;
}
