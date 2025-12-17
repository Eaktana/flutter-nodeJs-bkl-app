import 'dart:io';
import 'package:flutter/material.dart';
import '../../../shared/widgets/base_section_header.dart';
import 'hybrid_image_picker.dart';

class EditDocumentSection extends StatelessWidget {
  final String baseUrl;
  // เอกสารเดี่ยว
  final File? newImgLicense; final String? oldImgLicense;
  final File? newImgIdCard; final String? oldImgIdCard;
  final File? newImgFace; final String? oldImgFace;
  final File? newImgCarReg; final String? oldImgCarReg;
  // เอกสารกลุ่ม (Arrays)
  final List<File?> newImgCarSides; final List<String?> oldImgCarSides;
  final List<File?> newImgSafety; final List<String?> oldImgSafety;
  
  final Function(String key) onPickImage; 

  const EditDocumentSection({
    super.key,
    required this.baseUrl,
    required this.newImgLicense, required this.oldImgLicense,
    required this.newImgIdCard, required this.oldImgIdCard,
    required this.newImgFace, required this.oldImgFace,
    required this.newImgCarReg, required this.oldImgCarReg,
    required this.newImgCarSides, required this.oldImgCarSides,
    required this.newImgSafety, required this.oldImgSafety,
    required this.onPickImage,
  });

  // ✅ เพิ่มฟังก์ชันนี้: ช่วยแปลง Path Windows (\) เป็น Web (/) และเติม Slash ข้างหน้าถ้าขาด
  String? _cleanPath(String? path) {
    if (path == null || path.isEmpty) return null;
    
    // 1. เปลี่ยน \ เป็น /
    String clean = path.replaceAll('\\', '/');
    
    // 2. เติม / ข้างหน้า (ถ้ายังไม่มี) เพื่อเวลาไปต่อกับ baseUrl จะได้ไม่ติดกัน
    if (!clean.startsWith('/')) {
      clean = '/$clean';
    }
    
    return clean;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('3. เอกสารและรูปยืนยันตัวตน'),
        HybridImagePickerRow(
          label: 'รูปใบขับขี่*',
          newFile: newImgLicense, 
          oldUrl: _cleanPath(oldImgLicense), // ✅ เรียกใช้ _cleanPath
          baseUrl: baseUrl,
          onTap: () => onPickImage('imgLicense'),
        ),
        HybridImagePickerRow(
          label: 'รูปบัตรประชาชน*',
          newFile: newImgIdCard, 
          oldUrl: _cleanPath(oldImgIdCard), // ✅ เรียกใช้ _cleanPath
          baseUrl: baseUrl,
          onTap: () => onPickImage('imgIdCard'),
        ),
        HybridImagePickerRow(
          label: 'รูปหน้าตรง*',
          newFile: newImgFace, 
          oldUrl: _cleanPath(oldImgFace), // ✅ เรียกใช้ _cleanPath
          baseUrl: baseUrl,
          onTap: () => onPickImage('imgFace'),
        ),
        HybridImagePickerRow(
          label: 'สำเนาทะเบียนรถ*',
          newFile: newImgCarReg, 
          oldUrl: _cleanPath(oldImgCarReg), // ✅ เรียกใช้ _cleanPath
          baseUrl: baseUrl,
          onTap: () => onPickImage('imgCarReg'),
        ),

        const SizedBox(height: 24),
        const BaseSectionHeader('4. รูปขนส่ง 4 ด้าน'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.85,
          ),
          itemCount: 4,
          itemBuilder: (ctx, i) {
            final labels = ['ด้านหน้า', 'ด้านหลัง', 'ด้านซ้าย', 'ด้านขวา'];
            return Column(
              children: [
                Text(labels[i], style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                AspectRatio(
                  aspectRatio: 1,
                  child: HybridImagePickerBox(
                    newFile: newImgCarSides[i],
                    oldUrl: _cleanPath(oldImgCarSides[i]), // ✅ เรียกใช้ _cleanPath
                    baseUrl: baseUrl,
                    onTap: () => onPickImage('imgCarSide_$i'),
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),
        const BaseSectionHeader('5. อุปกรณ์ป้องกัน'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.7,
          ),
          itemCount: 3,
          itemBuilder: (ctx, i) {
            final labels = ['เสื้อสะท้อน', 'รองเท้า', 'หมอนรองล้อ'];
            return Column(
              children: [
                Text(labels[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                AspectRatio(
                  aspectRatio: 1,
                  child: HybridImagePickerBox(
                    newFile: newImgSafety[i],
                    oldUrl: _cleanPath(oldImgSafety[i]), // ✅ เรียกใช้ _cleanPath
                    baseUrl: baseUrl,
                    onTap: () => onPickImage('imgSafety_$i'),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}