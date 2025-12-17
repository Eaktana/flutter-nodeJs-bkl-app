import 'package:flutter/material.dart';

class ProfileMenuButton extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onLogout;

  const ProfileMenuButton({
    super.key, 
    required this.onEdit, 
    required this.onLogout
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.settings),
      tooltip: 'ตั้งค่า',
      onSelected: (String value) {
        if (value == 'edit') {
          onEdit();
        } else if (value == 'logout') {
          onLogout();}
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.black54),
              SizedBox(width: 12),
              Text('แก้ไขข้อมูลส่วนตัว'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: Colors.red),
              SizedBox(width: 12),
              Text('ออกจากระบบ', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }
}