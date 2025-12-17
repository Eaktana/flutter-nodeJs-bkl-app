import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
// ✅ 1. เพิ่ม Import สำหรับการบีบอัดไฟล์
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../../shared/widgets/base_section_header.dart';
import '../models/edit_helper_data.dart';
import 'hybrid_image_picker.dart';

class EditHelperSection extends StatefulWidget {
  final List<EditHelperData> helpers;
  final List<String> prefixes;
  final String baseUrl;
  final VoidCallback onAddHelper;
  final ValueChanged<int> onRemoveHelper;
  final Function(int, File) onPickHelperImage;
  final Function(int, String?) onPrefixChanged;

  const EditHelperSection({
    super.key,
    required this.helpers,
    required this.prefixes,
    required this.baseUrl,
    required this.onAddHelper,
    required this.onRemoveHelper,
    required this.onPickHelperImage,
    required this.onPrefixChanged,
  });

  @override
  State<EditHelperSection> createState() => _EditHelperSectionState();
}

class _EditHelperSectionState extends State<EditHelperSection> {
  bool _isPicking = false;

  String? _cleanPath(String? path) {
    if (path == null || path.isEmpty) return null;
    String clean = path.replaceAll('\\', '/');
    if (!clean.startsWith('/')) clean = '/$clean';
    return clean;
  }

  // ✅ 2. เพิ่มฟังก์ชันบีบอัดรูป (เหมือนหน้า EditScreen)
  Future<File?> _compressImage(File file) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final extension = p.extension(file.path);
      // ตั้งชื่อไฟล์ใหม่กันซ้ำ
      final newName = "helper_img_${DateTime.now().millisecondsSinceEpoch}$extension";
      final outPath = p.join(tempDir.path, newName);

      var result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        outPath,
        minWidth: 1024, // บีบความกว้าง
        minHeight: 1024, // บีบความสูง
        quality: 80,    // คุณภาพ 80%
        format: CompressFormat.jpeg,
      );
      return result != null ? File(result.path) : null;
    } catch (e) {
      debugPrint('Compression Error: $e');
      return file; // ถ้าบีบอัดพลาด ให้ใช้ไฟล์เดิมไปก่อน
    }
  }

  Future<void> _pickImage(BuildContext context, int index) async {
    if (_isPicking) return; // กันกดเบิ้ล

    setState(() {
      _isPicking = true;
    });

    try {
      final ImageSource? source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (BuildContext context) {
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('เลือกจากอัลบั้ม'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('ถ่ายรูป'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ),
          );
        },
      );

      if (source != null) {
        final picker = ImagePicker();
        // imageQuality ตรงนี้ช่วยได้นิดหน่อย แต่ compressImage ด้านล่างชัวร์กว่า
        final XFile? img = await picker.pickImage(source: source, imageQuality: 100); 
        
        if (img != null) {
          // ✅ 3. เรียกใช้ฟังก์ชันบีบอัดก่อนส่งกลับ
          File? compressedFile = await _compressImage(File(img.path));
          
          if (compressedFile != null && mounted) {
            widget.onPickHelperImage(index, compressedFile);
          }
        }
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const BaseSectionHeader('6. ข้อมูลเด็กรถ'),
            TextButton.icon(
              onPressed: widget.onAddHelper,
              icon: const Icon(Icons.add_circle),
              label: const Text('เพิ่มคน'),
            ),
          ],
        ),
        if (widget.helpers.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text('- ไม่มีเด็กรถ -', style: TextStyle(color: Colors.grey)),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.helpers.length,
          itemBuilder: (ctx, i) {
            final helper = widget.helpers[i];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text('คนที่ ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onRemoveHelper(i),
                        )
                      ],
                    ),
                    
                    DropdownButtonFormField<String>(
                      value: helper.prefix,
                      items: widget.prefixes.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => widget.onPrefixChanged(i, v),
                      decoration: const InputDecoration(labelText: 'คำนำหน้า', prefixIcon: Icon(Icons.person)),
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: helper.name,
                      decoration: const InputDecoration(labelText: 'ชื่อ-นามสกุล'),
                    ),

                    const SizedBox(height: 12),
                    TextFormField(
                      controller: helper.phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'เบอร์โทร'),
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('รูปสำเนาบัตรประชาชน', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ),
                    const SizedBox(height: 5),
                    
                    SizedBox(
                      height: 150, 
                      width: double.infinity,
                      child: HybridImagePickerBox(
                        newFile: helper.newIdCardImage,
                        oldUrl: _cleanPath(helper.existingImageUrl), 
                        baseUrl: widget.baseUrl,
                        onTap: () => _pickImage(context, i),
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