// lib/features/profile/screens/profile_screen.dart

import 'package:flutter/material.dart';

import '../../../core/services/profile_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/api_client.dart'; 

import 'edit_screen.dart';

import '../widgets/profile_header.dart';
import '../widgets/profile_info_section.dart';
import '../widgets/profile_helper_list.dart';
import '../widgets/profile_document_section.dart';
import '../widgets/profile_menu_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final AuthService _authService = AuthService();

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _profile;

  final String _baseUrl = ApiClient().baseUrl;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _profileService.getProfile();
      setState(() {
        _profile = data;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _navigateToEditProfile() async {
    // ส่งข้อมูล _profile ปัจจุบันไปให้หน้า Edit
    // (หน้า Edit ต้องรองรับ Key แบบใหม่ด้วยนะครับ)
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditScreen(initialProfileData: _profile!),
      ),
    );
    if (result == true) {
      _loadProfile();
    }
  }

  void _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }
  

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('โปรไฟล์')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 8),
              Text('โหลดโปรไฟล์ไม่สำเร็จ\n$_error', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _loadProfile, child: const Text('ลองใหม่')),
            ],
          ),
        ),
      );
    }

    final p = _profile ?? {};
    final documents = (p['documents'] as Map<String, dynamic>? ?? {});
    final helpers = (p['helpers'] as List<dynamic>? ?? []);
    
    // ✅ แก้ไขจุดที่ 1: ดึงรูปหน้าคนขับ (ใช้ Key ตาม Database)
    final String? imgFacePath = documents['driverFaceImageUrl']; 

    return Scaffold(
      appBar: AppBar(
        title: const Text('โปรไฟล์'),
        actions: [
          IconButton(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh),
            tooltip: 'รีโหลดข้อมูล',
          ),
          ProfileMenuButton(
            onEdit: _navigateToEditProfile,
            onLogout: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ProfileHeader(
              prefix: p['prefix'] ?? '',
              fullName: p['name'] ?? '', // ✅ แก้ key จาก fullName เป็น name
              username: p['username'] ?? '',
              phone: p['phone'] ?? '',
              profileImageUrl: imgFacePath, 
              baseUrl: _baseUrl,
            ),
            const SizedBox(height: 24),
            
            // ✅ ส่ง p ไป แต่ใน Widget ProfileInfoSection ต้องแก้การดึงค่าข้างในด้วยนะ
            ProfileInfoSection(profile: p),
            
            ProfileHelperList(helpers: helpers, baseUrl: _baseUrl),
            
            // ✅ ส่ง documents ไป แต่ใน Widget ProfileDocumentSection ต้องแก้ key เป็น ...ImageUrl ด้วย
            ProfileDocumentSection(documents: documents, baseUrl: _baseUrl),
          ],
        ),
      ),
    );
  }
}