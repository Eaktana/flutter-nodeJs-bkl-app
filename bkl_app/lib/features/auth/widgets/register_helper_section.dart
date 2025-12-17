import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../shared/widgets/base_section_header.dart';
import '../models/register_helper_data.dart'; 

class RegisterHelperSection extends StatelessWidget {
  final List<RegisterHelperData> helpers;
  final List<String> prefixes;
  final VoidCallback onAddHelper;
  final ValueChanged<int> onRemoveHelper;
  final Function(int, File) onPickHelperImage;
  final Function(int, String?) onPrefixChanged;

  const RegisterHelperSection({
    super.key,
    required this.helpers,
    required this.prefixes,
    required this.onAddHelper,
    required this.onRemoveHelper,
    required this.onPickHelperImage,
    required this.onPrefixChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const BaseSectionHeader('7. ข้อมูลเด็กรถ (ถ้ามี)'),
            TextButton.icon(
              onPressed: onAddHelper,
              icon: const Icon(Icons.add_circle),
              label: const Text('เพิ่มคน'),
            ),
          ],
        ),
        if (helpers.isEmpty) const Text('- ไม่มีเด็กรถ -', style: TextStyle(color: Colors.grey)),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: helpers.length,
          itemBuilder: (ctx, i) {
            final helper = helpers[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('คนที่ ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => onRemoveHelper(i),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 90,
                          child: DropdownButtonFormField<String>(
                            initialValue: helper.prefix,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'คำนำหน้า'),
                            items: prefixes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (v) => onPrefixChanged(i, v), 
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: helper.name, 
                            decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล'),
                            validator: (v) => (v == null || v.isEmpty) ? 'ระบุชื่อเด็กรถ' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: helper.phone, 
                      keyboardType: TextInputType.phone, 
                      decoration: const InputDecoration(labelText: 'เบอร์โทร'),
                      validator: (v) => (v == null || v.isEmpty) ? 'ระบุเบอร์โทร' : null,
                    ),
                    const SizedBox(height: 12),
                    const Text('รูปสำเนาบัตรประชาชน (เด็กรถ)*', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 5),
                    InkWell(
                      onTap: () async {
                        final picker = ImagePicker();
                        final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
                        if (img != null) {
                            onPickHelperImage(i, File(img.path)); 
                        }
                      },
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade50,
                        ),
                        child: helper.idCardImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(helper.idCardImage!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
                                  Text('แตะเพื่ออัปโหลดรูป', style: TextStyle(color: Colors.grey)),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}