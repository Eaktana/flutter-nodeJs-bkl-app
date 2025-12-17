// lib/chat_tab_screen.dart
import 'package:flutter/material.dart';
import 'chat_admin_screen.dart'; // import หน้าแชทจริง

class ChatTabScreen extends StatelessWidget {
  const ChatTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ห้องแชท"),
        centerTitle: false,
      ),
      body: ListView(
        children: [
          // สร้างรายการแชท (เหมือน Line)
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.support_agent, color: Colors.white),
            ),
            title: const Text("แอดมิน BKL"),
            subtitle: const Text("แตะเพื่อเริ่มสนทนา..."),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // ✨ เวทมนตร์อยู่ตรงนี้: Navigator.push
              // คำสั่งนี้จะเอาหน้า ChatAdminScreen มา "แปะทับ" หน้าจอทั้งหมด (รวมถึงเมนูด้วย)
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatAdminScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}