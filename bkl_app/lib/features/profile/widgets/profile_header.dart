import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String prefix;
  final String fullName;
  final String username;
  final String phone;
  final String? profileImageUrl; // รับแค่ Path (e.g., uploads/img.jpg)
  final String baseUrl; // ✅ รับ Base URL เข้ามา

  const ProfileHeader({
    super.key,
    required this.prefix,
    required this.fullName,
    required this.username,
    required this.phone,
    required this.baseUrl, // ✅ ต้องรับตัวนี้
    this.profileImageUrl,
  });
  
  // ✅ ฟังก์ชันช่วยสร้าง URL ที่สมบูรณ์และจัดการ Backslash
  String? _getValidUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    
    // 1. เปลี่ยน \ เป็น /
    String cleanPath = path.replaceAll('\\', '/');
    
    // 2. จัดการ BaseUrl ไม่ให้ Slash ซ้ำกัน
    String safeBaseUrl = baseUrl;
    if (safeBaseUrl.endsWith('/')) {
      safeBaseUrl = safeBaseUrl.substring(0, safeBaseUrl.length - 1);
    }
    
    // 3. เติม Slash หน้า Path ถ้าไม่มี
    if (!cleanPath.startsWith('/')) {
      cleanPath = '/$cleanPath';
    }
    
    // 4. คืนค่า Full URL
    return '$safeBaseUrl$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    // ✅ สร้าง URL ที่สมบูรณ์ก่อนใช้
    final fullImageUrl = _getValidUrl(profileImageUrl);
    final bool hasValidImage = fullImageUrl != null;
    
    // สร้างตัวอักษรย่อสำหรับ Fallback
    final String initialText = fullName.trim().isEmpty
        ? '?'
        : fullName.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').join();

    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: hasValidImage ? Colors.transparent : Theme.of(context).primaryColor,
          child: hasValidImage
              ? ClipOval( // ✅ ครอบด้วย ClipOval เพื่อให้เป็นวงกลม
                  child: Image.network(
                    fullImageUrl, // ✅ ใช้ Full URL ที่สร้างจากฟังก์ชัน
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => CircleAvatar( // Fallback หากโหลดรูปไม่ได้
                      radius: 32,
                      backgroundColor: Colors.grey.shade300,
                      child: Text(initialText, style: const TextStyle(fontSize: 24, color: Colors.black)),
                    ),
                  ),
                )
              : Text(
                  initialText,
                  style: const TextStyle(fontSize: 24, color: Colors.white),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$prefix $fullName',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text('เลขบัตร / Username: $username'),
              Text('เบอร์โทร: $phone'),
            ],
          ),
        ),
      ],
    );
  }
}