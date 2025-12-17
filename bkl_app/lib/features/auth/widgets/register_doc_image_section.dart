import 'dart:io';
import 'package:flutter/material.dart';
import '../../../shared/widgets/base_section_header.dart';
import '../../../shared/widgets/image_picker_row.dart';
import '../../../shared/widgets/image_picker_box.dart';

class RegisterDocImageSection extends StatelessWidget {
  final Function(String, Function(File)) onPickImage;
  
  final File? imgLicense;
  final File? imgIdCard;
  final File? imgFace;
  final File? imgCarReg;

  final List<File?> imgCarSides;
  final List<File?> imgSafety;

  const RegisterDocImageSection({
    super.key,
    required this.onPickImage,
    required this.imgLicense,
    required this.imgIdCard,
    required this.imgFace,
    required this.imgCarReg,
    required this.imgCarSides,
    required this.imgSafety,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BaseSectionHeader('4. เอกสารและรูปยืนยันตัวตน'),
        ImagePickerRow(
          label: '1. รูปใบขับขี่*',
          imageFile: imgLicense,
          onTap: () => onPickImage('imgLicense', (f) {}),
        ),
        ImagePickerRow(
          label: '2. รูปบัตรประชาชน*',
          imageFile: imgIdCard,
          onTap: () => onPickImage('imgIdCard', (f) {}),
        ),
        ImagePickerRow(
          label: '3. รูปหน้าตรง*',
          imageFile: imgFace,
          onTap: () => onPickImage('imgFace', (f) {}),
        ),
        ImagePickerRow(
          label: '4. สำเนาทะเบียนรถ*',
          imageFile: imgCarReg,
          onTap: () => onPickImage('imgCarReg', (f) {}),
        ),

        const SizedBox(height: 24),
        const BaseSectionHeader('5. รูปขนส่ง 4 ด้าน*'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: 4,
          itemBuilder: (ctx, i) {
            final labels = ['ด้านหน้า', 'ด้านหลัง', 'ด้านซ้าย', 'ด้านขวา'];
            return Column(
              children: [
                Text(labels[i], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                AspectRatio(
                  aspectRatio: 1.0, 
                  child: ImagePickerBox(
                    imageFile: imgCarSides[i], 
                    onTap: () => onPickImage('imgCarSide$i', (f) {}),
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),
        const BaseSectionHeader('6. อุปกรณ์ป้องกัน (3 รูป)*'),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.7,
          ),
          itemCount: 3,
          itemBuilder: (ctx, i) {
            final labels = ['เสื้อสะท้อน', 'รองเท้า', 'หมอนรองล้อ'];
            return Column(
              children: [
                Text(labels[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                AspectRatio(
                  aspectRatio: 1.0, 
                  child: ImagePickerBox(
                    imageFile: imgSafety[i], 
                    onTap: () => onPickImage('imgSafety$i', (f) {}),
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