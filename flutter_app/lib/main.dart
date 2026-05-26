import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/closet_screen.dart';
import 'screens/outfits_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/profile_screen.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  runApp(const ClosetAIApp());
}

class ClosetAIApp extends StatelessWidget {
  const ClosetAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClosetAI',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    supabase.auth.onAuthStateChange.listen((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final session = supabase.auth.currentSession;
    if (session == null) return const LoginScreen();
    return const MainNav();
  }
}

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _index = 0;

  final _screens = const [
    ClosetScreen(),
    OutfitsScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF222222))),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Text('👕', style: TextStyle(fontSize: 22)), label: 'Closet'),
            BottomNavigationBarItem(icon: Text('✨', style: TextStyle(fontSize: 22)), label: 'Outfits'),
            BottomNavigationBarItem(icon: Text('💬', style: TextStyle(fontSize: 22)), label: 'Estilista'),
            BottomNavigationBarItem(icon: Text('👤', style: TextStyle(fontSize: 22)), label: 'Perfil'),
          ],
        ),
      ),
    );
  }
}
