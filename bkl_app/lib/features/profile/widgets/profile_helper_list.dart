import 'package:flutter/material.dart';
import '../../../shared/widgets/section_title.dart';

class ProfileHelperList extends StatelessWidget {
  final List<dynamic> helpers;
  final String baseUrl;

  const ProfileHelperList({
    super.key,
    required this.helpers,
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
        const SectionTitle(title: 'เด็กรถ'),
        if (helpers.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text('- ไม่มีเด็กรถ -', style: TextStyle(color: Colors.grey)),
          )
        else
          ...helpers.map((h) {
            final hp = h as Map<String, dynamic>;
            
            // ❌ เดิม: final imgPath = hp['imgIdCard'] as String?;
            // ✅ แก้เป็น: ใช้ idCardImageUrl ให้ตรงกับ Database
            final imgPath = hp['idCardImageUrl'] as String?;
            
            final fullUrl = _getImageUrl(imgPath);

            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person),
              title: Text('${hp['prefix'] ?? ''} ${hp['name'] ?? ''}'),
              subtitle: Text('เบอร์โทร: ${hp['phone'] ?? '-'}'),
              trailing: (imgPath != null && imgPath.isNotEmpty)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        fullUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image, size: 30, color: Colors.grey),
                        ),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text('ไม่มีรูป', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ),
                    ),
            );
          }),
        const Divider(),
      ],
    );
  }
}