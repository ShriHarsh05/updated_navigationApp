import 'package:flutter/material.dart';
import 'package:provider/provider';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:classroom_navigator/widgets/greeting_box.dart';
import 'package:classroom_navigator/widgets/location_search_dropdown.dart';
import 'package:classroom_navigator/widgets/custom_bottom_nav_bar.dart';
import 'package:classroom_navigator/screens/recent_screen.dart';
import 'package:classroom_navigator/screens/settings_screen.dart';
import 'package:classroom_navigator/services/data_service.dart';
import 'package:classroom_navigator/services/pathfinding_service.dart';
import 'package:classroom_navigator/widgets/classroom_map_view.dart';
import 'package:classroom_navigator/screens/full_map_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String? fromLocation;
  String? toLocation;
  List<String> allClassrooms = [];
  bool _isDataLoading = true;
  List<GridPoint>? path;
  final PathfindingService _pathfindingService = PathfindingService();

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final dataService = DataService();
    final classrooms = await dataService.fetchClassroomNames();
    _pathfindingService.loadGrid('assets/maps/binary_paint_cleaned.png');
    setState(() {
      allClassrooms = classrooms;
      _isDataLoading = false;
      if (allClassrooms.isNotEmpty) {
        fromLocation = allClassrooms.first;
        if (allClassrooms.length > 1) {
          toLocation = allClassrooms[1];
        }
      }
    });
  }

  Future<void> _findPath() async {
    final dataService = DataService();
    final fromClassroom = dataService.getClassroomByName(fromLocation!);
    final toClassroom = dataService.getClassroomByName(toLocation!);

    if (fromClassroom == null || toClassroom == null) {
      return;
    }

    final start = GridPoint(x: fromClassroom.gridX, y: fromClassroom.gridY);
    final end = GridPoint(x: toClassroom.gridX, y: toClassroom.gridY);

    final result = await _pathfindingService.findPath(start, end);
    setState(() {
      path = result;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      // Already on Home
    } else if (index == 1) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => RecentScreen()));
    } else if (index == 2) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SettingsScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Classroom Navigator'),
        automaticallyImplyLeading: false,
      ),
      body: _isDataLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GreetingBox(
                    userName: user?.displayName ?? 'User',
                    userPhotoUrl: user?.photoURL,
                  ),
                  SizedBox(height: 20),
                  LocationSearchDropdown(
                    label: 'FROM Location',
                    onLocationSelected: (location) {
                      setState(() {
                        fromLocation = location;
                      });
                    },
                    suggestions: allClassrooms,
                    initialValue: fromLocation,
                  ),
                  SizedBox(height: 15),
                  LocationSearchDropdown(
                    label: 'TO Location',
                    onLocationSelected: (location) {
                      setState(() {
                        toLocation = location;
                      });
                    },
                    suggestions: allClassrooms,
                    initialValue: toLocation,
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Route Overview',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 10),
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: ClassroomMapView(
                      fromLocationName: fromLocation,
                      toLocationName: toLocation,
                      path: path,
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (fromLocation != null && toLocation != null) {
                          _findPath();
                        }
                      },
                      icon: Icon(Icons.alt_route),
                      label: Text('Show Route'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullMapScreen(
                              fromLocationName: fromLocation,
                              toLocationName: toLocation,
                              path: path,
                            ),
                          ),
                        );
                      },
                      child: Text('Full Map View'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}