import 'package:flutter/material.dart';
import '../../../core/services/order_service.dart';
import 'order_list_screen.dart'; // import หน้าหางาน

class MyJobScreen extends StatefulWidget {
  const MyJobScreen({super.key});

  @override
  State<MyJobScreen> createState() => _MyJobScreenState();
}

class _MyJobScreenState extends State<MyJobScreen> {
  final OrderService _orderService = OrderService();
  
  bool _loading = true;
  Map<String, dynamic>? _job; // เก็บข้อมูลงานปัจจุบัน (ถ้ามี)

  @override
  void initState() {
    super.initState();
    _loadMyJob();
  }

  // ดึงข้อมูลงานปัจจุบัน
  Future<void> _loadMyJob() async {
    setState(() => _loading = true);
    try {
      final job = await _orderService.getMyCurrentJob();
      if (mounted) {
        setState(() {
          _job = job;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        // แสดง Error เล็กน้อย
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
        );
      }
    }
  }

  // ฟังก์ชันปิดงาน (Complete Job)
  void _onCompleteJob() async {
    if (_job == null) return;

    // 1. ถามยืนยัน
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันปิดงาน'),
        content: const Text('คุณส่งสินค้าครบถ้วนและต้องการปิดงานนี้ใช่หรือไม่?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('ยกเลิก')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('ยืนยัน')),
        ],
      ),
    );

    if (confirm != true) return;

    // 2. เรียก API
    try {
      await _orderService.completeJob(_job!['id']);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎉 ปิดงานสำเร็จ! รับงานใหม่ได้เลย'), backgroundColor: Colors.green),
        );
        // รีโหลดหน้าจอ (ซึ่งมันจะกลายเป็นหน้าว่าง เพราะไม่มีงานค้างแล้ว)
        _loadMyJob();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ ปิดงานไม่สำเร็จ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // นำทางไปหน้าหางาน
  void _goToFindJob() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OrderListScreen()),
    ).then((_) => _loadMyJob()); // กลับมาแล้วเช็กใหม่ เผื่อรับงานมาแล้ว
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('งานปัจจุบันของฉัน'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMyJob,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    // กรณี: ไม่มีงานค้าง
    if (_job == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping_outlined, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('คุณยังไม่มีงานที่รับไว้', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _goToFindJob,
              icon: const Icon(Icons.search),
              label: const Text('ค้นหางานใหม่'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    // กรณี: มีงาน
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildJobHeader(),
          const SizedBox(height: 20),
          const Text('รายการจุดส่งสินค้า', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildDeliveryList(),
          const SizedBox(height: 30),
          
          // ปุ่มปิดงาน
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _onCompleteJob,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.check_circle),
              label: const Text('ส่งสินค้าครบแล้ว / ปิดงาน', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildJobHeader() {
    final status = _job!['status'] ?? '-';
    Color statusColor = Colors.blue;
    if (status == 'ACCEPTED') statusColor = Colors.orange;
    if (status == 'SHIPPED') statusColor = Colors.purple;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('SN: ${_job!['shippingNoteNumber']}', 
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow(Icons.monetization_on, 'ค่าจ้าง', '${_job!['priceAmount']} บาท'),
            const SizedBox(height: 8),
            _infoRow(Icons.directions_car, 'ประเภทรถ', '${_job!['truckType']}'),
            const SizedBox(height: 8),
            _infoRow(Icons.person, 'Planner', '${_job!['plannerName']}'),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryList() {
    final List deliveries = _job!['deliveryOrders'] ?? [];
    
    if (deliveries.isEmpty) return const Text('- ไม่มีข้อมูลจุดส่ง -');

    return Column(
      children: deliveries.map((d) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            leading: const CircleAvatar(child: Icon(Icons.location_on, size: 20)),
            title: Text(d['customerName'] ?? 'ไม่ระบุชื่อ'),
            subtitle: Text(d['area'] ?? '-'),
            childrenPadding: const EdgeInsets.all(16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoRow(Icons.description, 'DO Number', d['deliveryOrderNumber']),
              const SizedBox(height: 8),
              _infoRow(Icons.phone, 'เบอร์โทร', d['customerPhone'] ?? '-'),
              const SizedBox(height: 8),
              _infoRow(Icons.home, 'ที่อยู่', d['customerAddress'] ?? '-'),
              const Divider(),
              const Text('สินค้า:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...(d['models'] as List? ?? []).map((m) => Padding(
                padding: const EdgeInsets.only(left: 16, top: 4),
                child: Text('• ${m['modelName']} (x${m['quantity']})'),
              )),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
        Expanded(child: Text(value)),
      ],
    );
  }
}