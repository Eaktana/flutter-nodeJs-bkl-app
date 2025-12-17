// lib/home_screen.dart
import 'package:flutter/material.dart';

import '../profile/screen/profile_screen.dart';
import '../jobs/screens/order_list_screen.dart';
import '../jobs/screens/my_job_screen.dart';
import '../chat/chat_tab_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // ✅ โปรไฟล์: สร้างครั้งเดียว แล้วใช้ซ้ำ ไม่รีเซ็ต state
  late final ProfileScreen _profilePage;

  @override
  void initState() {
    super.initState();
    _profilePage = const ProfileScreen();
  }

  // ✅ ฟังก์ชันเลือกหน้าตาม index
  Widget _buildPage() {
    switch (_currentIndex) {
      case 0:
        return _profilePage;               // ใช้ instance เดิมตลอด

      case 1:
        return const OrderListScreen();     // สร้างใหม่ทุกครั้งเวลาสลับมา

      case 2:
        return const MyJobScreen();       // สร้างใหม่ทุกครั้ง

      case 3:
        return const ChatTabScreen();      // สร้างใหม่ทุกครั้ง

      default:
        return _profilePage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildPage(),   // ⬅️ ใช้ฟังก์ชันเลือกหน้า

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'โปรไฟล์',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'งานที่เปิด',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'งานของฉัน',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'แชทแอดมิน',
          ),
        ],
      ),
    );
  }
}
