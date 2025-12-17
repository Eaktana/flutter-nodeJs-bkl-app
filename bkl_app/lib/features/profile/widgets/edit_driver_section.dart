import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/base_section_header.dart'; // ใช้ Shared Widget

class EditDriverSection extends StatelessWidget {
  final List<String> prefixes;
  final String? driverPrefix;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final DateTime? dob;
  final ValueChanged<String?> onPrefixChanged;
  final VoidCallback onSelectDate;

  const EditDriverSection({
    super.key,
    required this.prefixes,
    required this.driverPrefix,
    required this.nameCtrl,
    required this.phoneCtrl,
    required this.dob,
    required this.onPrefixChanged,
    required this.onSelectDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('1. ข้อมูลคนขับ'),
        DropdownButtonFormField<String>(
          decoration: const InputDecoration(labelText: 'คำนำหน้า*', prefixIcon: Icon(Icons.person)),
          value: driverPrefix,
          items: prefixes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onPrefixChanged,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล (คนขับ)*'),
          validator: (v) => v!.isEmpty ? 'ระบุชื่อ' : null,
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onSelectDate,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'วัน/เดือน/ปีเกิด*'),
            child: Text(
              dob == null 
                ? 'เลือกวันที่' 
                : DateFormat('d MMMM yyyy', 'th').format(dob!),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'เบอร์โทรศัพท์*'),
          validator: (v) => v!.isEmpty ? 'ระบุเบอร์โทร' : null,
        ),
      ],
    );
  }
}