import 'package:flutter/material.dart';
import '../../../shared/widgets/base_section_header.dart'; // ตรวจสอบ path นี้ว่าถูกต้องในโปรเจคคุณ

class RegisterAddressSection extends StatelessWidget {
  final TextEditingController addrDetailCtrl;
  final TextEditingController addrMooCtrl;
  final TextEditingController addrSoiCtrl;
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

  const RegisterAddressSection({
    super.key,
    required this.addrDetailCtrl,
    required this.addrMooCtrl,
    required this.addrSoiCtrl,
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
        const BaseSectionHeader('3. ที่อยู่ปัจจุบัน'),
        TextFormField(
          controller: addrDetailCtrl,
          decoration: const InputDecoration(labelText: 'บ้านเลขที่ / อาคาร / ห้อง*'),
          validator: (v) => (v == null || v.isEmpty) ? 'ระบุบ้านเลขที่' : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: TextFormField(controller: addrMooCtrl, decoration: const InputDecoration(labelText: 'หมู่ / ถนน'))),
            const SizedBox(width: 12),
            Expanded(child: TextFormField(controller: addrSoiCtrl, decoration: const InputDecoration(labelText: 'ซอย / ตรอก'))),
          ],
        ),
        const SizedBox(height: 12),
        
        // --- ส่วนจังหวัด ---
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'จังหวัด*'),
          menuMaxHeight: 350,
          initialValue: selectedProvinceId,
          items: provinces.map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(
              value: item['id'],
              // ✅ แก้ไข: ใช้ 'name' แทน 'provinceName'
              child: Text(item['name'] ?? ''), 
            );
          }).toList(),
          onChanged: onProvinceChanged,
          validator: (v) => v == null ? 'เลือกจังหวัด' : null,
        ),
        const SizedBox(height: 12),

        // --- ส่วนอำเภอ ---
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'อำเภอ / เขต*'),
          menuMaxHeight: 350,
          initialValue: selectedDistrictId,
          items: districts.map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(
              value: item['id'],
              // ✅ แก้ไข: ใช้ 'name' แทน 'districtName'
              child: Text(item['name'] ?? ''),
            );
          }).toList(),
          onChanged: onDistrictChanged,
          validator: (v) => v == null ? 'เลือกอำเภอ' : null,
        ),
        const SizedBox(height: 12),

        // --- ส่วนตำบล ---
        DropdownButtonFormField<int>(
          decoration: const InputDecoration(labelText: 'ตำบล / แขวง*'),
          menuMaxHeight: 350,
          initialValue: selectedSubdistrictId,
          items: subdistricts.map<DropdownMenuItem<int>>((item) {
            return DropdownMenuItem<int>(
              value: item['id'],
              // ✅ แก้ไข: ใช้ 'name' แทน 'subDistrictName'
              child: Text(item['name'] ?? ''),
            );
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