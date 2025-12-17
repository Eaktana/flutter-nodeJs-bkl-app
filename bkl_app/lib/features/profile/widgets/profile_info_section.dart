import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // ✅ แนะนำให้ลง package intl เพื่อแปลงวันที่สวยๆ (ถ้าไม่มีให้ลบ DateFormat ออก)
import '../../../shared/widgets/section_title.dart';
import '../../../shared/widgets/info_row.dart';

class ProfileInfoSection extends StatelessWidget {
  final Map<String, dynamic> profile;

  const ProfileInfoSection({super.key, required this.profile});

  // ฟังก์ชันช่วยแปลงวันที่ (ถ้าไม่ใช้ intl ให้ตัดเหลือแค่ substring)
  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return '-';
    try {
      final date = DateTime.parse(isoString);
      // แบบง่าย: 2025-12-17
      return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      // แบบสวย (ถ้าลง intl): DateFormat('d MMM yyyy').format(date);
    } catch (_) {
      return isoString;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. ✅ ดึงข้อมูลที่อยู่แบบเจาะลึก (Nested Object)
    // เพราะ Prisma ส่งมาแบบ: subdistrict -> district -> province
    final subdistrictObj = profile['subdistrict'] ?? {};
    final districtObj = subdistrictObj['district'] ?? {};
    final provinceObj = districtObj['province'] ?? {};

    // 2. ✅ ดึงชื่อออกมาจาก Object
    final subdistrictName = subdistrictObj['name'] ?? '-';
    final districtName = districtObj['name'] ?? '-';
    final provinceName = provinceObj['name'] ?? '-';
    final zipCode = subdistrictObj['zipCode'] ?? '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'ข้อมูลส่วนตัว'),
        // ✅ แก้ Key: dob -> dateOfBirth
        InfoRow(label: 'วันเกิด', value: _formatDate(profile['dateOfBirth'])), 
        const Divider(),

        const SectionTitle(title: 'ที่อยู่'),
        InfoRow(label: 'บ้านเลขที่ / อาคาร', value: profile['addressDetail'] ?? '-'),
        
        // ✅ แก้ Key: addressMoo -> addressBuilding (ถ้ามี)
        if (profile['addressBuilding']?.toString().isNotEmpty == true)
          InfoRow(label: 'หมู่ / อาคาร', value: profile['addressBuilding']),
          
        // ✅ แก้ Key: addressSoi -> addressStreet (ถ้ามี)
        if (profile['addressStreet']?.toString().isNotEmpty == true)
          InfoRow(label: 'ซอย / ถนน', value: profile['addressStreet']),
          
        // ✅ ใช้ตัวแปรที่ดึงมาจาก Nested Object ด้านบน
        InfoRow(label: 'ตำบล', value: subdistrictName),
        InfoRow(label: 'อำเภอ', value: districtName),
        InfoRow(label: 'จังหวัด', value: provinceName),
        InfoRow(label: 'รหัสไปรษณีย์', value: zipCode),
        const Divider(),

        const SectionTitle(title: 'ผู้ติดต่อฉุกเฉิน'),
        // ✅ แก้ Key: contact... -> emergencyContact...
        InfoRow(
          label: 'ชื่อ', 
          value: '${profile['emergencyContactPrefix'] ?? ''} ${profile['emergencyContactName'] ?? '-'}'.trim()
        ),
        InfoRow(label: 'เบอร์โทร', value: profile['emergencyContactPhone'] ?? '-'),
        InfoRow(label: 'ความสัมพันธ์', value: profile['emergencyContactRelation'] ?? '-'),
        const Divider(),
      ],
    );
  }
}