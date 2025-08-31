import 'package:flutter/material.dart';
import 'package:classroom_navigator/services/pathfinding_service.dart';
import 'package:classroom_navigator/widgets/classroom_map_view.dart';
import 'package:classroom_navigator/services/data_service.dart';

class FullMapScreen extends StatelessWidget {
  final String? fromLocationName;
  final String? toLocationName;
  final List<GridPoint>? path;

  const FullMapScreen({
    Key? key,
    this.fromLocationName,
    this.toLocationName,
    this.path,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Full Map View'),
      ),
      body: Center(
        child: ClassroomMapView(
          fromLocationName: fromLocationName,
          toLocationName: toLocationName,
          path: path,
        ),
      ),
    );
  }
}
