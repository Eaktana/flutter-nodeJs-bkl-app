// lib/features/jobs/models/shipping_note_model.dart

// 1. Item ใน DO
class DoLineItem {
  final String model;
  final double cbm;
  final int qty;

  DoLineItem({required this.model, required this.cbm, required this.qty});

  factory DoLineItem.fromJson(Map<String, dynamic> json) {
    return DoLineItem(
      model: json['modelName'] ?? '',
      cbm: double.tryParse(json['cbm'].toString()) ?? 0.0,
      qty: int.tryParse(json['quantity'].toString()) ?? 0,
    );
  }
}

// 2. DO (ใบส่งของ)
class DoItemModel {
  final String doNo;
  final String customer;
  final String address;
  final String area;
  final String brand;
  final String deliveryDate;
  final String receiveDate;
  final String shippingDate;
  final String statusReceive;
  final String statusShipping;
  final List<DoLineItem> lines;

  DoItemModel({
    required this.doNo,
    required this.customer,
    required this.address,
    required this.area,
    required this.brand,
    required this.deliveryDate,
    required this.receiveDate,
    required this.shippingDate,
    required this.statusReceive,
    required this.statusShipping,
    required this.lines,
  });

  factory DoItemModel.fromJson(Map<String, dynamic> json) {
    var list = json['items'] as List? ?? [];
    List<DoLineItem> linesList = list.map((i) => DoLineItem.fromJson(i)).toList();

    return DoItemModel(
      doNo: json['doNumber'] ?? '',
      customer: json['customerName'] ?? '',
      address: json['address'] ?? '',
      area: json['area'] ?? '',
      brand: json['brand'] ?? '',
      deliveryDate: _formatDate(json['deliveryDueDate']),
      receiveDate: _formatDate(json['receivedAt']),
      shippingDate: _formatDate(json['shippedAt']),
      statusReceive: json['statusReceive'] ?? 'PENDING',
      statusShipping: json['statusShipping'] ?? 'PENDING',
      lines: linesList,
    );
  }

  // Helper สำหรับแปลงวันที่
  static String _formatDate(dynamic dateString) {
    if (dateString == null) return '-';
    try {
      DateTime date = DateTime.parse(dateString.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return '-';
    }
  }

  double get totalCbm => lines.fold(0.0, (sum, line) => sum + line.cbm);
  int get totalQty => lines.fold(0, (sum, line) => sum + line.qty);
}

// 3. Shipping Note (ใบงานหลัก)
class ShippingNoteModel {
  final String id;
  final String snNo;
  final String shipOutDate;
  final String planner;
  final String driverName;
  final String plateNo;
  final String truckType;
  final List<DoItemModel> doList;

  ShippingNoteModel({
    required this.id,
    required this.snNo,
    required this.shipOutDate,
    required this.planner,
    required this.driverName,
    required this.plateNo,
    required this.truckType,
    required this.doList,
  });

  factory ShippingNoteModel.fromJson(Map<String, dynamic> json) {
    var list = json['deliveryOrders'] as List? ?? [];
    List<DoItemModel> doList = list.map((i) => DoItemModel.fromJson(i)).toList();

    return ShippingNoteModel(
      id: json['id'].toString(),
      snNo: json['snNumber'] ?? '',
      shipOutDate: DoItemModel._formatDate(json['shipOutDate']),
      planner: json['plannerName'] ?? '',
      driverName: json['driverName'] ?? '',
      plateNo: json['plateNo'] ?? '',
      truckType: json['truckType'] ?? '',
      doList: doList,
    );
  }

  double get totalCbm => doList.fold(0.0, (sum, item) => sum + item.totalCbm);
  int get totalQty => doList.fold(0, (sum, item) => sum + item.totalQty);
}