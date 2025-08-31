import 'package:flutter/material.dart';
import 'package:classroom_navigator/services/pathfinding_service.dart';

class PathDrawer extends StatelessWidget {
  final List<GridPoint>? path;
  final double mapWidth;
  final double mapHeight;
  final double gridXRatio;
  final double gridYRatio;

  const PathDrawer({
    Key? key,
    required this.path,
    required this.mapWidth,
    required this.mapHeight,
    required this.gridXRatio,
    required this.gridYRatio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(mapWidth, mapHeight),
      painter: _PathPainter(
        path: path,
        gridXRatio: gridXRatio,
        gridYRatio: gridYRatio,
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  final List<GridPoint>? path;
  final double gridXRatio;
  final double gridYRatio;

  _PathPainter({
    this.path,
    required this.gridXRatio,
    required this.gridYRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (path == null || path!.isEmpty) {
      return;
    }

    final paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final pathPainter = Path();
    
    // Move to the starting point
    pathPainter.moveTo(
      path!.first.x * gridXRatio,
      path!.first.y * gridYRatio,
    );
    
    // Draw lines to the subsequent points
    for (var i = 1; i < path!.length; i++) {
      pathPainter.lineTo(
        path![i].x * gridXRatio,
        path![i].y * gridYRatio,
      );
    }
    
    canvas.drawPath(pathPainter, paint);
  }

  @override
  bool shouldRepaint(covariant _PathPainter oldDelegate) {
    return oldDelegate.path != path;
  }
}
