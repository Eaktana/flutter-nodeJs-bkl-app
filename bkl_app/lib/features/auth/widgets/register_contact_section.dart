// ไฟล์: register_contact_section.dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/base_section_header.dart';

class RegisterContactSection extends StatelessWidget {
  final List<String> prefixes;
  final String? contactPrefix;
  final TextEditingController contactNameCtrl;
  final TextEditingController contactPhoneCtrl;
  final TextEditingController contactRelCtrl;
  final ValueChanged<String?> onPrefixChanged;

  const RegisterContactSection({
    super.key,
    required this.prefixes,
    required this.contactPrefix,
    required this.contactNameCtrl,
    required this.contactPhoneCtrl,
    required this.contactRelCtrl,
    required this.onPrefixChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('8. ผู้ติดต่อฉุกเฉิน*'),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(
            labelText: 'คำนำหน้า (ผู้ติดต่อฉุกเฉิน)*', 
            prefixIcon: Icon(Icons.person),
          ),
          initialValue: contactPrefix,
          items: prefixes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onPrefixChanged,
          validator: (v) => v == null ? 'เลือกคำนำหน้า' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: contactNameCtrl,
          decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล*'),
          // ✅ แก้ไข: Null-safe validator
          validator: (v) => (v == null || v.isEmpty) ? 'ระบุชื่อ' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: contactPhoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'เบอร์โทรศัพท์*'),
          // ✅ แก้ไข: Null-safe validator
          validator: (v) => (v == null || v.isEmpty) ? 'ระบุเบอร์โทร' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: contactRelCtrl,
          decoration: const InputDecoration(labelText: 'ความสัมพันธ์*'),
          // ✅ แก้ไข: Null-safe validator
          validator: (v) => (v == null || v.isEmpty) ? 'ระบุความสัมพันธ์' : null,
        ),
      ],
    );
  }
}