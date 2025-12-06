import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkLoginStatus()),
      ],
      child: MaterialApp(
        title: 'Flutter Laravel Auth',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        // Switch between Login and Home based on auth state
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            // While checking shared preferences, you might want to show a splash screen
            // For now, if not authenticated, show login.
            return auth.isAuthenticated ? const HomeScreen() : const LoginScreen();
          },
        ),
      ),
    );
  }
}