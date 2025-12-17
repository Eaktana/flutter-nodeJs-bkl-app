import 'package:flutter/material.dart';
import '../../../shared/widgets/base_section_header.dart';

class EditAddressSection extends StatelessWidget {
  final TextEditingController detailCtrl;
  final TextEditingController mooCtrl;
  final TextEditingController soiCtrl;
  final List<dynamic> provinces;
  final List<dynamic> districts;
  final List<dynamic> subdistricts;
  final int? selectedProvinceId;
  final int? selectedDistrictId;
  final int? selectedSubdistrictId;
  final String zipCode;
  final ValueChanged<int?> onProvinceChanged;
  final ValueChanged<int?> onDistrictChanged;
  final ValueChanged<int?> onSubdistrictChanged;

  const EditAddressSection({
    super.key,
    required this.detailCtrl,
    required this.mooCtrl,
    required this.soiCtrl,
    required this.provinces,
    required this.districts,
    required this.subdistricts,
    required this.selectedProvinceId,
    required this.selectedDistrictId,
    required this.selectedSubdistrictId,
    required this.zipCode,
    required this.onProvinceChanged,
    required this.onDistrictChanged,
    required this.onSubdistrictChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('2. ที่อยู่ปัจจุบัน'),
        TextFormField(
          controller: detailCtrl,
          decoration: const InputDecoration(labelText: 'บ้านเลขที่ / อาคาร / ห้อง*'),
          validator: (v) => v!.isEmpty ? 'ระบุบ้านเลขที่' : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: TextFormField(controller: mooCtrl, decoration: const InputDecoration(labelText: 'หมู่ / ถนน'))),
            const SizedBox(width: 12),
            Expanded(child: TextFormField(controller: soiCtrl, decoration: const InputDecoration(labelText: 'ซอย / ตรอก'))),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'จังหวัด*'),
          value: selectedProvinceId,
          items: provinces.map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(value: item['id'], child: Text(item['nameTh']));
          }).toList(),
          onChanged: onProvinceChanged,
          validator: (v) => v == null ? 'เลือกจังหวัด' : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'อำเภอ / เขต*'),
          value: selectedDistrictId,
          items: districts.map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(value: item['id'], child: Text(item['nameTh']));
          }).toList(),
          onChanged: onDistrictChanged,
          validator: (v) => v == null ? 'เลือกอำเภอ' : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'ตำบล / แขวง*'),
          value: selectedSubdistrictId,
          items: subdistricts.map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(value: item['id'], child: Text(item['nameTh']));
          }).toList(),
          onChanged: onSubdistrictChanged,
          validator: (v) => v == null ? 'เลือกตำบล' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: ValueKey(zipCode),
          initialValue: zipCode,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'รหัสไปรษณีย์',
            filled: true,
            fillColor: Color(0xFFEEEEEE),
          ),
        ),
      ],
    );
  }
}