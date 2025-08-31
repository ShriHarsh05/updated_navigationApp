import 'package:flutter/material.dart';
import 'package:classroom_navigator/services/data_service.dart';
import 'package:classroom_navigator/services/pathfinding_service.dart';
import 'package:classroom_navigator/widgets/path_drawer.dart';

class ClassroomMapView extends StatefulWidget {
  final String? fromLocationName;
  final String? toLocationName;
  final List<GridPoint>? path;

  const ClassroomMapView({
    Key? key,
    this.fromLocationName,
    this.toLocationName,
    this.path,
  }) : super(key: key);

  @override
  _ClassroomMapViewState createState() => _ClassroomMapViewState();
}

class _ClassroomMapViewState extends State<ClassroomMapView> {
  final DataService _dataService = DataService();
  final String mapImagePath = 'assets/maps/Third Floor-Model-1.jpg';
  final double mapPixelWidth = 700; // Estimated from your map file
  final double mapPixelHeight = 700; // Estimated from your map file
  
  // The map has a grid from 1 to 70 in X and 1 to 65 in Y.
  final int gridWidth = 70;
  final int gridHeight = 65;

  @override
  Widget build(BuildContext context) {
    // Calculate the ratio to convert grid coordinates to pixel coordinates
    final double gridXRatio = mapPixelWidth / gridWidth;
    final double gridYRatio = mapPixelHeight / gridHeight;

    final fromLocation = _dataService.getClassroomByName(widget.fromLocationName);
    final toLocation = _dataService.getClassroomByName(widget.toLocationName);

    return Stack(
      children: [
        Image.asset(mapImagePath),
        
        if (widget.path != null)
          PathDrawer(
            path: widget.path,
            mapWidth: mapPixelWidth,
            mapHeight: mapPixelHeight,
            gridXRatio: gridXRatio,
            gridYRatio: gridYRatio,
          ),

        // Marker for FROM location
        if (fromLocation != null)
          Positioned(
            left: fromLocation.gridX * gridXRatio - 20, // Offset for icon center
            top: fromLocation.gridY * gridYRatio - 40,
            child: Icon(Icons.pin_drop, color: Colors.green, size: 40),
          ),
          
        // Marker for TO location
        if (toLocation != null)
          Positioned(
            left: toLocation.gridX * gridXRatio - 20,
            top: toLocation.gridY * gridYRatio - 40,
            child: Icon(Icons.flag, color: Colors.red, size: 40),
          ),
      ],
    );
  }
}
