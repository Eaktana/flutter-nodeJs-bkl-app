// services/job_service.dart
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../features/jobs/models/job_model.dart';
import '../../features/jobs/models/shipping_note_model.dart';
import 'api_client.dart';

class JobService {
  final ApiClient _client = ApiClient();

  Future<List<JobModel>> getOpenJobs() async {
    final data = await _client.getJson('/jobs/shipping-notes/open');
    return (data as List).map((json) => JobModel.fromJson(json)).toList();
  }

  Future<List<ShippingNoteModel>> getMyJobs() async {
    final data = await _client.getJson('/jobs/shipping-notes/my-jobs');
    return (data as List).map((json) => ShippingNoteModel.fromJson(json)).toList();
  }

  Future<bool> updateDoStatus({
    required String doNumber,
    required String type,
    required String remark,
    File? photoShop,
    File? photoSign,
  }) async {
    // ✅ แก้จุดที่ 3: เติม /jobs ตรงนี้ด้วย เพราะมันอยู่นอก _client.get
    var uri = Uri.parse('${_client.baseUrl}/jobs/delivery-orders/$doNumber/status');
    var request = http.MultipartRequest('PUT', uri);

    // ขอ Headers ที่มี Token จาก ApiClient
    final headers = await _client.getHeaders(isMultipart: true);
    request.headers.addAll(headers);

    request.fields['type'] = type;
    request.fields['remark'] = remark;
    request.fields['status'] = 'COMPLETED';
    request.fields['timestamp'] = DateTime.now().toIso8601String();

    if (photoShop != null) {
      request.files.add(await http.MultipartFile.fromPath('photoShop', photoShop.path));
    }
    if (photoSign != null) {
      request.files.add(await http.MultipartFile.fromPath('photoSign', photoSign.path));
    }

    final streamedRes = await request.send();
    return streamedRes.statusCode == 200 || streamedRes.statusCode == 201;
  }

  Future<ShippingNoteModel?> getShippingNoteBySN(String snNumber) async {
  try {
    // Path สำหรับดึงรายละเอียด SN (ตาม jobRoutes.js: router.get('/api/shipping-notes/:snNumber', ...)
    // และ index.js: app.use('/jobs', jobRoutes)
    final response = await _client.getJson('/jobs/api/shipping-notes/$snNumber'); 

    if (response is Map<String, dynamic> && response.isNotEmpty) {
      return ShippingNoteModel.fromJson(response);
    }
    return null;
  } catch (e) {
    print('Error fetching SN detail: $e');
    throw Exception('ไม่สามารถดึงรายละเอียดงาน SN $snNumber ได้');
  }
}
}