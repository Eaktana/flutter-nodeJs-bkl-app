import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // อย่าลืม import intl
import '../../../core/services/order_service.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final OrderService _orderService = OrderService();
  bool _isLoading = false;

  // --- Controllers สำหรับ Shipping Note (ใบงานหลัก) ---
  final _snNumberCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _plannerCtrl = TextEditingController();
  final _truckTypeCtrl = TextEditingController();

  // --- Data Structure สำหรับเก็บรายการลูก (Dynamic List) ---
  List<DeliveryOrderFormModel> _deliveryOrders = [];

  @override
  void initState() {
    super.initState();
    // เริ่มต้นให้มี 1 จุดส่งของเสมอ
    _addDeliveryOrder();
  }

  // เพิ่มจุดส่งของ
  void _addDeliveryOrder() {
    setState(() {
      _deliveryOrders.add(DeliveryOrderFormModel());
    });
  }

  // ลบจุดส่งของ
  void _removeDeliveryOrder(int index) {
    setState(() {
      _deliveryOrders.removeAt(index);
    });
  }

  // Save Function
  void _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. แปลงข้อมูลจาก Controller เป็น JSON ตามโครงสร้าง Prisma
      final body = {
        "shippingNoteNumber": _snNumberCtrl.text.trim(),
        "priceAmount": int.tryParse(_priceCtrl.text) ?? 0,
        "plannerName": _plannerCtrl.text.trim(),
        "truckType": _truckTypeCtrl.text.trim(),
        
        // Map รายการลูก (Delivery Orders)
        "deliveryOrders": _deliveryOrders.map((d) {
          return {
            "deliveryOrderNumber": d.doNumberCtrl.text.trim(),
            "customerName": d.customerNameCtrl.text.trim(),
            "customerPhone": d.customerPhoneCtrl.text.trim(),
            "customerAddress": d.customerAddressCtrl.text.trim(),
            "area": d.areaCtrl.text.trim(),
            "pickupContactName": d.pickupNameCtrl.text.trim(),
            "pickupContactPhone": d.pickupPhoneCtrl.text.trim(),
            "pickupAddress": d.pickupAddressCtrl.text.trim(),
            "brand": d.brandCtrl.text.trim(),
            
            // จัดการวันที่ (ถ้าไม่ได้เลือก ให้ส่ง null หรือค่า default)
            "plannedReceiveAt": d.plannedDate?.toIso8601String(),
            "dueAt": d.dueDate?.toIso8601String(),

            // Map รายการหลาน (Models)
            "models": d.models.map((m) {
              return {
                "modelName": m.nameCtrl.text.trim(),
                "cubicMeters": double.tryParse(m.cbmCtrl.text) ?? 0.0,
                "quantity": int.tryParse(m.qtyCtrl.text) ?? 1,
              };
            }).toList(),
          };
        }).toList(),
      };

      // 2. เรียก Service
      await _orderService.createOrder(body);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ สร้างใบงานสำเร็จ'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true); // ส่งค่า true กลับไปเพื่อสั่ง refresh หน้า List
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ สร้างไม่สำเร็จ: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('สร้างใบงานใหม่')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildShippingNoteSection(),
            const SizedBox(height: 20),
            _buildDeliveryOrdersList(),
            const SizedBox(height: 30),
            
            // ปุ่ม Save
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _onSubmit,
                icon: _isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                  : const Icon(Icons.save),
                label: Text(_isLoading ? 'กำลังบันทึก...' : 'บันทึกใบงาน'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 50), // พื้นที่เผื่อ Keyboard
          ],
        ),
      ),
    );
  }

  // --- Widget: ส่วนข้อมูลหลัก (Shipping Note) ---
  Widget _buildShippingNoteSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ข้อมูลใบงาน (Shipping Note)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            const SizedBox(height: 8),
            TextFormField(
              controller: _snNumberCtrl,
              decoration: const InputDecoration(labelText: 'เลขที่ Shipping Note *', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'กรุณาระบุ' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ค่าจ้าง (บาท) *', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'กรุณาระบุ' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _truckTypeCtrl,
                    decoration: const InputDecoration(labelText: 'ประเภทรถ (เช่น 6 ล้อ) *', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'กรุณาระบุ' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _plannerCtrl,
              decoration: const InputDecoration(labelText: 'ชื่อ Planner *', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'กรุณาระบุ' : null,
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget: รายการจุดส่ง (Delivery Orders) ---
  Widget _buildDeliveryOrdersList() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('รายการจุดส่งสินค้า', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            OutlinedButton.icon(
              onPressed: _addDeliveryOrder,
              icon: const Icon(Icons.add),
              label: const Text('เพิ่มจุดส่ง'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._deliveryOrders.asMap().entries.map((entry) {
          int index = entry.key;
          DeliveryOrderFormModel item = entry.value;
          return _buildSingleDeliveryOrder(index, item);
        }).toList(),
      ],
    );
  }

  Widget _buildSingleDeliveryOrder(int index, DeliveryOrderFormModel item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.blue.shade200)),
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text('จุดส่งที่ ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _removeDeliveryOrder(index),
        ),
        childrenPadding: const EdgeInsets.all(16),
        children: [
          // 1. DO Number & Brand
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: item.doNumberCtrl,
                  decoration: const InputDecoration(labelText: 'เลขที่ DO *', filled: true, fillColor: Colors.white),
                  validator: (v) => v!.isEmpty ? 'ระบุ' : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: item.brandCtrl,
                  decoration: const InputDecoration(labelText: 'ยี่ห้อสินค้า', filled: true, fillColor: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          // 2. Customer Info
          const Text('ลูกค้าปลายทาง', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 4),
          TextFormField(
            controller: item.customerNameCtrl,
            decoration: const InputDecoration(labelText: 'ชื่อลูกค้า', filled: true, fillColor: Colors.white),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: item.customerAddressCtrl,
            decoration: const InputDecoration(labelText: 'ที่อยู่จัดส่ง', filled: true, fillColor: Colors.white),
            maxLines: 2,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: item.customerPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'เบอร์โทร', filled: true, fillColor: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: item.areaCtrl,
                  decoration: const InputDecoration(labelText: 'เขต/โซน', filled: true, fillColor: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          // 3. Pickup Info
          const Text('ข้อมูลการรับของ (Pickup)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 4),
          TextFormField(
            controller: item.pickupAddressCtrl,
            decoration: const InputDecoration(labelText: 'สถานที่รับของ', filled: true, fillColor: Colors.white),
          ),
          
          const SizedBox(height: 12),
          // 4. Dates (Date Picker)
          Row(
            children: [
              Expanded(child: _buildDatePicker(context, 'วันรับของ', item.plannedDate, (d) => setState(() => item.plannedDate = d))),
              const SizedBox(width: 10),
              Expanded(child: _buildDatePicker(context, 'กำหนดส่ง (Due)', item.dueDate, (d) => setState(() => item.dueDate = d))),
            ],
          ),

          const Divider(height: 30),
          
          // 5. Models (Nested List)
          _buildModelsList(item),
        ],
      ),
    );
  }

  // Helper สร้าง Date Picker Field
  Widget _buildDatePicker(BuildContext context, String label, DateTime? date, Function(DateTime) onSelect) {
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(
          context: context, 
          initialDate: date ?? DateTime.now(), 
          firstDate: DateTime(2020), 
          lastDate: DateTime(2030)
        );
        if (d != null) onSelect(d);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, filled: true, fillColor: Colors.white),
        child: Text(
          date != null ? DateFormat('dd/MM/yyyy').format(date) : '-',
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  // --- Widget: รายการสินค้า (Models) ---
  Widget _buildModelsList(DeliveryOrderFormModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('รายการรุ่นสินค้า (Models)', style: TextStyle(fontWeight: FontWeight.bold)),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  order.models.add(ModelFormModel());
                });
              },
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('เพิ่มรุ่น'),
            ),
          ],
        ),
        if (order.models.isEmpty) 
          const Text('- ไม่มีรายการ -', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
        
        ...order.models.asMap().entries.map((entry) {
          int mIndex = entry.key;
          ModelFormModel model = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Expanded(flex: 3, child: TextFormField(
                  controller: model.nameCtrl,
                  decoration: const InputDecoration(labelText: 'ชื่อรุ่น', isDense: true, filled: true, fillColor: Colors.white),
                  validator: (v) => v!.isEmpty ? '!' : null,
                )),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: TextFormField(
                  controller: model.cbmCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'CBM', isDense: true, filled: true, fillColor: Colors.white),
                )),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: TextFormField(
                  controller: model.qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Qty', isDense: true, filled: true, fillColor: Colors.white),
                )),
                IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red, size: 20),
                  onPressed: () {
                    setState(() {
                      order.models.removeAt(mIndex);
                    });
                  },
                )
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}

// ==========================================
// Helper Classes สำหรับเก็บ State ของ Form
// ==========================================

class DeliveryOrderFormModel {
  // Controllers
  final doNumberCtrl = TextEditingController();
  final customerNameCtrl = TextEditingController();
  final customerPhoneCtrl = TextEditingController();
  final customerAddressCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final pickupNameCtrl = TextEditingController();
  final pickupPhoneCtrl = TextEditingController();
  final pickupAddressCtrl = TextEditingController();
  final brandCtrl = TextEditingController();
  
  // Date State
  DateTime? plannedDate;
  DateTime? dueDate;

  // Nested List
  List<ModelFormModel> models = [];

  DeliveryOrderFormModel() {
    // เพิ่ม model เริ่มต้นให้ 1 อันเสมอ
    models.add(ModelFormModel());
  }
}

class ModelFormModel {
  final nameCtrl = TextEditingController();
  final cbmCtrl = TextEditingController();
  final qtyCtrl = TextEditingController(text: '1');
}