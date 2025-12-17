import 'package:logger/logger.dart';
import 'api_client.dart';

class OrderService {
  final ApiClient _apiClient = ApiClient();
  
  // Logger เอาไว้ดู log สวยๆ
  final Logger _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, printEmojis: true),
  );

  // ==========================================
  // 1. ดูงานที่ว่าง (Available Orders)
  // ==========================================
  Future<Map<String, dynamic>> getAvailableOrders({int page = 1}) async {
    try {
      // ส่ง query param ?page=1 ไปด้วย
      final response = await _apiClient.getJson(
        '/orders/available',
        query: {'page': page.toString()},
      );
      
      // Response จะหน้าตาประมาณ: { "data": [...], "total": 10, "page": 1 }
      return response; 
    } catch (e) {
      _logger.e('Get Available Orders Failed', error: e);
      rethrow;
    }
  }

  // ==========================================
  // 2. ดูงานปัจจุบันของฉัน (My Current Job)
  // ==========================================
  Future<Map<String, dynamic>?> getMyCurrentJob() async {
    try {
      final response = await _apiClient.getJson('/orders/my-job');
      
      // ถ้า Backend ส่ง null หรือ empty map มา แปลว่าไม่มีงาน
      if (response == null || (response is Map && response.isEmpty)) {
        return null;
      }
      return response;
    } catch (e) {
      _logger.e('Get My Job Failed', error: e);
      rethrow;
    }
  }

  // ==========================================
  // 3. กดรับงาน (Pick Order)
  // ==========================================
  Future<void> pickOrder(int orderId) async {
    try {
      _logger.i('Picking order: $orderId');
      
      // ใช้ PATCH ตามที่คุยกัน (Body ว่างเปล่าก็ได้ เพราะเราเอา ID จาก URL)
      await _apiClient.patchJson('/orders/$orderId/pick', {});
      
      _logger.i('Pick order success');
    } catch (e) {
      _logger.e('Pick Order Failed', error: e);
      rethrow; // โยน error ไปให้ UI จัดการ (เช่น แจ้งเตือนว่า "งานเต็มแล้ว")
    }
  }

  // ==========================================
  // 4. ปิดงาน (Complete Job)
  // ==========================================
  Future<void> completeJob(int orderId) async {
    try {
      _logger.i('Completing order: $orderId');
      
      await _apiClient.patchJson('/orders/$orderId/complete', {});
      
      _logger.i('Job completed');
    } catch (e) {
      _logger.e('Complete Job Failed', error: e);
      rethrow;
    }
  }

  // ==========================================
  // 5. ดูรายละเอียดงาน (Get Detail)
  // ==========================================
  Future<Map<String, dynamic>> getOrderDetail(int orderId) async {
    try {
      final response = await _apiClient.getJson('/orders/$orderId');
      return response;
    } catch (e) {
      _logger.e('Get Order Detail Failed', error: e);
      rethrow;
    }
  }

  // ==========================================
  // 6. สร้างใบงานใหม่ (Admin Create Order)
  // ==========================================
  Future<void> createOrder(Map<String, dynamic> data) async {
    try {
      _logger.i('Creating order...');
      await _apiClient.postJson('/orders', data); // ยิง POST ไปที่ /orders
      _logger.i('Create order success');
    } catch (e) {
      _logger.e('Create Order Failed', error: e);
      rethrow;
    }
  }
}