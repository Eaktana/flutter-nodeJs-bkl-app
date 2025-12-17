import 'package:flutter/material.dart';
import '../../../core/services/order_service.dart';
import 'create_order_screen.dart'; // อย่าลืมสร้างไฟล์นี้นะครับ (ดูข้อ 2)

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final OrderService _orderService = OrderService();
  
  bool _loading = true;
  String? _error;
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  // ฟังก์ชันดึงงาน
  Future<void> _loadOrders() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // เรียก API /orders/available
      final res = await _orderService.getAvailableOrders();
      
      setState(() {
        // Backend ส่งมารูปแบบ { "data": [...], "total": ... }
        _orders = res['data'] ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // ฟังก์ชันกดรับงาน (มี Popup ถามยืนยันก่อน)
  void _onPickOrder(int id) async {
    // 1. แสดง Popup ถามก่อน
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันรับงาน'),
        content: const Text('คุณต้องการรับงานนี้ใช่หรือไม่?\n(เมื่อรับแล้วจะไม่สามารถรับงานอื่นเพิ่มได้)'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // ตอบ No
            child: const Text('ยกเลิก', style: TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true), // ตอบ Yes
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );

    // ถ้ากด "ยกเลิก" หรือกดปิดไปเฉยๆ ให้หยุดทำงาน
    if (confirm != true) return;

    // 2. ถ้าตอบ "ยืนยัน" ค่อยเรียก API
    try {
      // แสดง Loading เล็กน้อยเพื่อความสมูท (Optional)
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => const Center(child: CircularProgressIndicator()),
        );
      }

      await _orderService.pickOrder(id);

      // ปิด Loading
      if (mounted) Navigator.pop(context); 
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ รับงานสำเร็จ!'), backgroundColor: Colors.green),
        );
        // รีเฟรชรายการ
        _loadOrders();
      }
    } catch (e) {
      // ปิด Loading (กรณี Error)
      if (mounted && Navigator.canPop(context)) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ รับงานไม่สำเร็จ: $e'), backgroundColor: Colors.red),
        );
        // รีเฟรชรายการด้วย เผื่อว่างานโดนคนอื่นแย่งไปแล้ว
        _loadOrders();
      }
    }
  }



  // ฟังก์ชันนำทางไปหน้าสร้าง Order
  void _navigateToCreate() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateOrderScreen()),
    );
    
    // ถ้าสร้างเสร็จแล้วกลับมา ให้รีเฟรชรายการ
    if (result == true) {
      _loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('งานที่รับได้'),
        actions: [
          // ✅ ปุ่ม Link ไปหน้าสร้าง Order
          IconButton(
            onPressed: _navigateToCreate,
            icon: const Icon(Icons.add_circle_outline, size: 28),
            tooltip: 'สร้างใบงานใหม่',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 8),
            Text('เกิดข้อผิดพลาด: $_error'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadOrders, child: const Text('ลองใหม่')),
          ],
        ),
      );
    }

    if (_orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('ไม่มีงานว่างในขณะนี้', style: TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _loadOrders, child: const Text('รีเฟรช')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          final deliveryCount = order['_count']?['deliveryOrders'] ?? 0;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: เลข Shipping Note + ราคา
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order['shippingNoteNumber'] ?? '-',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                      ),
                      Text(
                        '฿${order['priceAmount'] ?? 0}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ],
                  ),
                  const Divider(),
                  
                  // Detail
                  _buildInfoRow(Icons.local_shipping, 'รถ: ${order['truckType'] ?? '-'}'),
                  const SizedBox(height: 4),
                  _buildInfoRow(Icons.person, 'Planner: ${order['plannerName'] ?? '-'}'),
                  const SizedBox(height: 4),
                  _buildInfoRow(Icons.location_on, 'จุดส่งของ: $deliveryCount จุด'),
                  
                  const SizedBox(height: 16),
                  
                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _onPickOrder(order['id']),
                      icon: const Icon(Icons.touch_app),
                      label: const Text('กดรับงานนี้'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(text, style: TextStyle(color: Colors.grey[800])),
      ],
    );
  }
}