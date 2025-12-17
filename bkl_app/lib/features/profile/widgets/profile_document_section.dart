import 'package:flutter/material.dart';
import '../../../shared/widgets/section_title.dart';

class ProfileDocumentSection extends StatelessWidget {
  final Map<String, dynamic> documents;
  final String baseUrl;

  const ProfileDocumentSection({
    super.key,
    required this.documents,
    required this.baseUrl,
  });

  String _getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';

    String cleanPath = path.replaceAll('\\', '/');
    String safeBaseUrl = baseUrl;
    if (safeBaseUrl.endsWith('/')) {
      safeBaseUrl = safeBaseUrl.substring(0, safeBaseUrl.length - 1);
    }
    if (!cleanPath.startsWith('/')) {
      cleanPath = '/$cleanPath';
    }
    return '$safeBaseUrl$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'เอกสารและรูปรถ'),
        
        // 1. ✅ เมนูเอกสารยืนยันตัวตน (แก้ Key ให้ตรง Database)
        _buildExpansionTile(
          context,
          title: 'เอกสารส่วนตัว (สำคัญ)',
          icon: Icons.assignment_ind_outlined,
          children: [
            _buildDocImage('ใบขับขี่', documents['driverLicenseImageUrl'], showFull: false), 
            _buildDocImage('บัตรประชาชน', documents['driverIdCardImageUrl'], showFull: false),
            _buildDocImage('ทะเบียนรถ', documents['vehicleRegistrationImageUrl'], showFull: false),
          ],
        ),
        
        // 2. ✅ เมนูรูปรถ 4 ด้าน (แก้ Key ให้ตรง Database)
        _buildExpansionTile(
          context,
          title: 'รูปรถ 4 ด้าน',
          icon: Icons.local_shipping_outlined,
          children: [
            _buildImageGridRow('หน้า-หลัง', documents['vehicleFrontImageUrl'], documents['vehicleBackImageUrl']),
            _buildImageGridRow('ซ้าย-ขวา', documents['vehicleLeftImageUrl'], documents['vehicleRightImageUrl']),
            const SizedBox(height: 12),
          ],
        ),
        
        // 3. ✅ เมนูอุปกรณ์เซฟตี้ (แก้ Key ให้ตรง Database)
        _buildExpansionTile(
          context,
          title: 'อุปกรณ์ความปลอดภัย',
          icon: Icons.safety_divider_outlined,
          children: [
            _buildImageGridRow(
              'อุปกรณ์', 
              documents['safetyVestImageUrl'], 
              documents['safetyShoesImageUrl'], 
              img3: documents['wheelChockImageUrl']
            ),
            const SizedBox(height: 12),
          ],
        ),
        
        const SizedBox(height: 24),
      ],
    );
  }

  // ✅ Widget สำหรับ ExpansionTile (เหมือนเดิม)
  Widget _buildExpansionTile(BuildContext context, {required String title, required IconData icon, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        childrenPadding: const EdgeInsets.all(16).copyWith(top: 0),
        children: children,
      ),
    );
  }

  // ✅ _buildDocImage (เหมือนเดิม)
  Widget _buildDocImage(String label, String? filePath, {bool showFull = true}) {
    if (filePath == null || filePath.isEmpty) return Container();

    final fullUrl = _getImageUrl(filePath);

    final Widget imageWidget = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        fullUrl,
        height: showFull ? 150 : 80, 
        width: showFull ? double.infinity : 80,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: showFull ? 150 : 80,
            width: showFull ? double.infinity : 80,
            color: Colors.grey.shade200,
            alignment: Alignment.center,
            child: const Icon(Icons.broken_image, color: Colors.grey),
          );
        },
      ),
    );
    
    if (!showFull) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(width: 80, child: imageWidget),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          imageWidget,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ✅ _buildImageGridRow (เหมือนเดิม)
  Widget _buildImageGridRow(String title, String? path1, String? path2, {String? img3}) {
    final hasAny = path1?.isNotEmpty == true || path2?.isNotEmpty == true || img3?.isNotEmpty == true;
    if (!hasAny) return Container();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        Row(
          children: [
            Expanded(child: _buildSmallImage(path1)),
            const SizedBox(width: 8),
            Expanded(child: _buildSmallImage(path2)),
            if (img3 != null) ...[
              const SizedBox(width: 8),
              Expanded(child: _buildSmallImage(img3)),
            ],
          ],
        ),
      ],
    );
  }

  // ✅ _buildSmallImage (เหมือนเดิม)
  Widget _buildSmallImage(String? path) {
    if (path == null || path.isEmpty) {
      return Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Center(child: Text('ไม่มีรูป', style: TextStyle(color: Colors.grey, fontSize: 10))),
      );
    }

    final fullUrl = _getImageUrl(path);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        fullUrl,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 100,
            color: Colors.grey.shade200,
            child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
          );
        },
      ),
    );
  }
}