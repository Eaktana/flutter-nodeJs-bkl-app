// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import 'core/services/auth_service.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart'; 
import 'features/auth/screens/register_screen.dart'; 

import 'features/home/home_screen.dart'; 


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'th';
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BKL Logistics',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        fontFamily: 'Sarabun',
        
        // ปรับแต่ง Theme ของ Input Decoration เล็กน้อยให้สวยงาม
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
      // กำหนดหน้าแรกเป็น AuthGate เพื่อเช็คว่า Login หรือยัง
      home: const AuthGate(),
      
      // กำหนด Routes สำหรับเปลี่ยนหน้า
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/forgot': (_) => const ForgotPasswordScreen(),
      },

      // --- ส่วนจัดการภาษา (Localization) ---
      supportedLocales: const [
        Locale('th', 'TH'), // ภาษาไทย
        Locale('en', 'US'), // ภาษาอังกฤษ
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // บังคับให้เริ่มด้วยภาษาไทย
      locale: const Locale('th', 'TH'),
    );
  }
}

// Widget สำหรับตรวจสอบสถานะ Login ก่อนเข้าแอป
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();
  bool _checking = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    // ตรวจสอบ Token ใน SharedPreferences
    final ok = await _authService.isLoggedIn();
    
    if (!mounted) return;
    setState(() {
      _loggedIn = ok;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ระหว่างเช็ค Token ให้หมุนติ้วๆ ไปก่อน
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return _loggedIn ? const HomeScreen() : const LoginScreen();
  }
}

// import 'package:flutter/material.dart';
// import 'app.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const App());
// }