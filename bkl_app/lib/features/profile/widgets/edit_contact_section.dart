import 'package:flutter/material.dart';
import '../../../shared/widgets/base_section_header.dart';

class EditContactSection extends StatelessWidget {
  final List<String> prefixes;
  final String? contactPrefix;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController relCtrl;
  final ValueChanged<String?> onPrefixChanged;

  const EditContactSection({
    super.key,
    required this.prefixes,
    required this.contactPrefix,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.relCtrl,
    required this.onPrefixChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('7. ผู้ติดต่อฉุกเฉิน'),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'คำนำหน้า*', prefixIcon: Icon(Icons.person)),
          value: contactPrefix,
          items: prefixes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onPrefixChanged,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล*'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'เบอร์โทรศัพท์*'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: relCtrl,
          decoration: const InputDecoration(labelText: 'ความสัมพันธ์*'),
        ),
      ],
    );
  }
}