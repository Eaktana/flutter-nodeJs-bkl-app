// ไฟล์: register_driver_info_section.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/base_section_header.dart';

class RegisterDriverInfoSection extends StatelessWidget {
  final List<String> prefixes;
  final String? driverPrefix;
  final TextEditingController driverNameCtrl;
  final TextEditingController driverPhoneCtrl;
  final DateTime? driverDob;
  final ValueChanged<String?> onPrefixChanged;
  final VoidCallback onSelectDate;

  const RegisterDriverInfoSection({
    super.key,
    required this.prefixes,
    required this.driverPrefix,
    required this.driverNameCtrl,
    required this.driverPhoneCtrl,
    required this.driverDob,
    required this.onPrefixChanged,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('2. ข้อมูลคนขับ'),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'คำนำหน้า*', prefixIcon: Icon(Icons.person)),
          initialValue: driverPrefix,
          items: prefixes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onPrefixChanged,
          validator: (v) => v == null ? 'เลือกคำนำหน้า' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: driverNameCtrl,
          decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล (คนขับ)*'),
          validator: (v) => (v == null || v.isEmpty) ? 'ระบุชื่อ' : null,
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onSelectDate,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'วัน/เดือน/ปีเกิด*'),
            child: Text(
              driverDob == null 
                ? 'เลือกวันที่' 
                : DateFormat('d MMMM yyyy', 'th').format(driverDob!),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: driverPhoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'เบอร์โทรศัพท์*'),
          // ✅ แก้ไข: Null-safe validator
          validator: (v) => (v == null || v.isEmpty) ? 'ระบุเบอร์โทร' : null,
        ),
      ],
    );
  }
}