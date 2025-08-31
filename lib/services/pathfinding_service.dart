import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;

class GridPoint {
  final int x;
  final int y;

  const GridPoint({required this.x, required this.y});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GridPoint && other.x == x && other.y == y;
  }

  @override
  int get hashCode => Object.hash(x, y);
  
  @override
  String toString() => 'GridPoint(x: $x, y: $y)';
}

class PathNode {
  final GridPoint position;
  final int cost;
  final int heuristic;
  final PathNode? parent;
  final int g;
  final int h;
  final int f;

  PathNode({
    required this.position,
    required this.cost,
    required this.heuristic,
    required this.g,
    required this.h,
    required this.f,
    this.parent,
  });
}

class PathfindingService {
  List<List<int>>? _grid;
  int _width = 0;
  int _height = 0;

  Future<void> loadGrid(String imagePath) async {
    final ByteData data = await rootBundle.load(imagePath);
    final List<int> bytes = data.buffer.asUint8List();
    final img.Image? image = img.decodeImage(Uint8List.fromList(bytes));

    if (image != null) {
      _width = image.width;
      _height = image.height;
      _grid = List.generate(
        _height,
        (y) => List.generate(
          _width,
          (x) {
            final pixel = image.getPixel(x, y);
            // Assuming black pixels (all color channels are low) are obstacles
            // and white (all high) are walkable paths.
            final int red = img.getRed(pixel);
            final int green = img.getGreen(pixel);
            final int blue = img.getBlue(pixel);
            return (red > 200 && green > 200 && blue > 200) ? 0 : 1; // 0 for walkable, 1 for obstacle
          },
        ),
      );
      print('Grid loaded successfully. Dimensions: $_width x $_height');
    } else {
      print('Failed to load map image from assets.');
    }
  }

  bool isWalkable(int x, int y) {
    if (_grid == null || x < 0 || y < 0 || x >= _width || y >= _height) {
      return false;
    }
    return _grid![y][x] == 0;
  }
  
  List<GridPoint>? findPath(GridPoint start, GridPoint end) {
    if (_grid == null) {
      print('Grid not loaded. Cannot find path.');
      return null;
    }
    
    final openSet = PriorityQueue<PathNode>((a, b) => a.f.compareTo(b.f));
    final startNode = PathNode(position: start, cost: 0, heuristic: 0, g: 0, h: _findHeuristic(start, end), f: _findHeuristic(start, end));
    openSet.add(startNode);
    final cameFrom = <GridPoint, PathNode>{};
    final gScore = <GridPoint, int>{};
    gScore[start] = 0;
    
    while(openSet.isNotEmpty) {
      final current = openSet.removeFirst();
      if(current.position == end) {
        return _reconstructPath(cameFrom, current);
      }
      
      for(final neighbor in _getNeighbors(current.position)) {
        final tentativeGScore = gScore[current.position]! + 1;
        
        if(tentativeGScore < (gScore[neighbor] ?? double.infinity).toInt()) {
          cameFrom[neighbor] = current;
          gScore[neighbor] = tentativeGScore;
          final hScore = _findHeuristic(neighbor, end);
          final fScore = tentativeGScore + hScore;
          final neighborNode = PathNode(
            position: neighbor,
            cost: 0,
            heuristic: hScore,
            g: tentativeGScore,
            h: hScore,
            f: fScore,
            parent: current,
          );
          if(!openSet.contains(neighborNode)) {
            openSet.add(neighborNode);
          }
        }
      }
    }
    
    return null;
  }
  
  List<GridPoint> _getNeighbors(GridPoint point) {
    final neighbors = <GridPoint>[];
    final dx = [0, 0, 1, -1];
    final dy = [1, -1, 0, 0];
    
    for(int i=0; i<4; i++) {
      final newX = point.x + dx[i];
      final newY = point.y + dy[i];
      
      if(isWalkable(newX, newY)) {
        neighbors.add(GridPoint(x: newX, y: newY));
      }
    }
    
    return neighbors;
  }
  
  int _findHeuristic(GridPoint start, GridPoint end) {
    return sqrt(pow((start.x - end.x), 2) + pow((start.y - end.y), 2)).toInt();
  }
  
  List<GridPoint> _reconstructPath(Map<GridPoint, PathNode> cameFrom, PathNode current) {
    final path = <GridPoint>[];
    path.add(current.position);
    while(cameFrom.containsKey(current.position)) {
      current = cameFrom[current.position]!;
      path.add(current.position);
    }
    return path.reversed.toList();
  }
}