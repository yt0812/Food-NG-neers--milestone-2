import 'package:flutter/material.dart';
import 'package:thymetoeat/notifications/automated_notification.dart';
import 'package:thymetoeat/widgets/homepage_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'authentication/auth_screen.dart';
import 'firebase_options.dart';
import 'garden/garden_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AutomatedNotification notificationService = AutomatedNotification();
  await notificationService.init();
  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: AuthScreen());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.username});

  final String username; // for signup/login

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  int streak = 0;

  // if child file changed the streak, update the streak in parent file
  void _updateParentStreak(int newStreak) {
    setState(() {
      streak = newStreak;
    });
  }

  // what is shown when I change to the diff tabs
  List<Widget> get _viewOptions => [
    HomePage(streak: streak, onStreakChanged: _updateParentStreak),
    Text("This will be the Calendar."),
    GardenView(uid: FirebaseAuth.instance.currentUser!.uid),
    Text("This will be the Settings."),
  ];

  // sets the index of the current tab that I tapped
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 252, 241, 212),
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: const Color.fromARGB(226, 158, 191, 159),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User ID button
            Container(
              alignment: .center,
              width: 110,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: .circular(20.0),
                border: Border.all(
                  color: const Color.fromARGB(255, 85, 114, 88),
                ),
                color: const Color.fromARGB(255, 191, 220, 192),
              ),

              child: Column(
                children: [
                  Text(
                    widget.username,
                    style: TextStyle(fontWeight: FontWeight(900), height: 1.5),
                    overflow: TextOverflow.ellipsis, //if name is too long it shortens to ...
                  ),
                  Icon(Icons.account_circle, size: 43.0),
                ],
              ),
            ),

            // Streak Counter
            Container(
              alignment: .center,
              width: 110,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: .circular(20.0),
                border: Border.all(
                  color: const Color.fromARGB(255, 85, 114, 88),
                ),
                color: const Color.fromARGB(255, 191, 220, 192),
              ),

              child: Column(
                children: [
                  Text(
                    'STREAK',
                    style: TextStyle(fontWeight: FontWeight(900), height: 1.5),
                  ),
                  Text(
                    "$streak",
                    style: TextStyle(fontSize: 45.0, height: 1.0),
                  ), // to change
                ],
              ),
            ),

            // Streak Savers/bees counter
            Container(
              alignment: .center,
              width: 110,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: .circular(20.0),
                border: Border.all(
                  color: const Color.fromARGB(255, 85, 114, 88),
                ),
                color: const Color.fromARGB(255, 191, 220, 192),
              ),

              child: Column(
                children: [
                  SizedBox(height: 4.0),
                  Text(
                    "STREAK\nSAVERS",
                    style: TextStyle(fontWeight: FontWeight(900), height: 1.0),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("0 ", style: TextStyle(fontSize: 24.0)), // to change
                      Icon(Icons.emoji_nature),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: _viewOptions,
      ),

      //bottom navigation bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: Color.fromARGB(255, 31, 68, 31),
            width: 1.0,
          ),
        ),

        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color.fromARGB(255, 252, 241, 212),
          showUnselectedLabels: true,
          unselectedItemColor: const Color.fromARGB(225, 118, 145, 119),
          selectedItemColor: const Color.fromARGB(223, 7, 65, 7),
          selectedLabelStyle: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight(900),
          ),

          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 40.0),
              label: 'HOME',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined, size: 40.0),
              label: 'CALENDAR',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_florist_outlined, size: 40.0),
              label: 'GARDEN',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings, size: 40.0),
              label: 'SETTINGS',
            ),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}




