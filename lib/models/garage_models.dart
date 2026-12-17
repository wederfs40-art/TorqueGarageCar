import 'dart:convert';

enum OrderStatus {
  orcamento('Orçamento'),
  aguardandoPecas('Aguardando Peças'),
  emExecucao('Em Execução'),
  finalizada('Finalizada'),
  entregue('Entregue');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == value || e.label == value,
      orElse: () => OrderStatus.orcamento,
    );
  }
}

class Customer {
  final String id;
  final String name;
  final String phone;
  final String document;
  final String email;
  final String address;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.document = '',
    this.email = '',
    this.address = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'document': document,
        'email': email,
        'address': address,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        phone: json['phone'] ?? '',
        document: json['document'] ?? '',
        email: json['email'] ?? '',
        address: json['address'] ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      );
}

class Vehicle {
  final String id;
  final String customerId;
  final String plate;
  final String brand;
  final String model;
  final String year;
  final String color;
  final int mileage;
  final String chassis;

  Vehicle({
    required this.id,
    required this.customerId,
    required this.plate,
    required this.brand,
    required this.model,
    this.year = '',
    this.color = '',
    this.mileage = 0,
    this.chassis = '',
  });

  String get displayName => '$brand $model ($plate)';

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'plate': plate,
        'brand': brand,
        'model': model,
        'year': year,
        'color': color,
        'mileage': mileage,
        'chassis': chassis,
      };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: json['id'] ?? '',
        customerId: json['customerId'] ?? '',
        plate: json['plate'] ?? '',
        brand: json['brand'] ?? '',
        model: json['model'] ?? '',
        year: json['year'] ?? '',
        color: json['color'] ?? '',
        mileage: (json['mileage'] ?? 0) as int,
        chassis: json['chassis'] ?? '',
      );
}

class PartItem {
  final String id;
  final String code;
  final String name;
  final String category;
  final int quantity;
  final int minQuantity;
  final double costPrice;
  final double salePrice;

  PartItem({
    required this.id,
    required this.code,
    required this.name,
    this.category = 'Geral',
    required this.quantity,
    this.minQuantity = 2,
    required this.costPrice,
    required this.salePrice,
  });

  bool get isLowStock => quantity <= minQuantity;

  PartItem copyWith({
    String? code,
    String? name,
    String? category,
    int? quantity,
    int? minQuantity,
    double? costPrice,
    double? salePrice,
  }) =>
      PartItem(
        id: id,
        code: code ?? this.code,
        name: name ?? this.name,
        category: category ?? this.category,
        quantity: quantity ?? this.quantity,
        minQuantity: minQuantity ?? this.minQuantity,
        costPrice: costPrice ?? this.costPrice,
        salePrice: salePrice ?? this.salePrice,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'category': category,
        'quantity': quantity,
        'minQuantity': minQuantity,
        'costPrice': costPrice,
        'salePrice': salePrice,
      };

  factory PartItem.fromJson(Map<String, dynamic> json) => PartItem(
        id: json['id'] ?? '',
        code: json['code'] ?? '',
        name: json['name'] ?? '',
        category: json['category'] ?? 'Geral',
        quantity: (json['quantity'] ?? 0) as int,
        minQuantity: (json['minQuantity'] ?? 2) as int,
        costPrice: (json['costPrice'] ?? 0).toDouble(),
        salePrice: (json['salePrice'] ?? 0).toDouble(),
      );
}

class ServiceItem {
  final String id;
  final String name;
  final String description;
  final double defaultPrice;
  final int estimatedMinutes;

  ServiceItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.defaultPrice,
    this.estimatedMinutes = 60,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'defaultPrice': defaultPrice,
        'estimatedMinutes': estimatedMinutes,
      };

  factory ServiceItem.fromJson(Map<String, dynamic> json) => ServiceItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        defaultPrice: (json['defaultPrice'] ?? 0).toDouble(),
        estimatedMinutes: (json['estimatedMinutes'] ?? 60) as int,
      );
}

class OrderLineItem {
  final String id;
  final String name;
  final bool isPart;
  final int quantity;
  final double unitPrice;
  final String? partId;

  OrderLineItem({
    required this.id,
    required this.name,
    required this.isPart,
    required this.quantity,
    required this.unitPrice,
    this.partId,
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isPart': isPart,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'partId': partId,
      };

  factory OrderLineItem.fromJson(Map<String, dynamic> json) => OrderLineItem(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        isPart: json['isPart'] ?? false,
        quantity: (json['quantity'] ?? 1) as int,
        unitPrice: (json['unitPrice'] ?? 0).toDouble(),
        partId: json['partId'],
      );
}

class ServiceOrder {
  final String id;
  final int number;
  final String customerId;
  final String vehicleId;
  final OrderStatus status;
  final String complaint;
  final String diagnosis;
  final Map<String, bool> checklist;
  final List<OrderLineItem> items;
  final double discount;
  final String paymentMethod;
  final bool isPaid;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String notes;

  ServiceOrder({
    required this.id,
    required this.number,
    required this.customerId,
    required this.vehicleId,
    required this.status,
    required this.complaint,
    this.diagnosis = '',
    Map<String, bool>? checklist,
    List<OrderLineItem>? items,
    this.discount = 0,
    this.paymentMethod = 'PIX',
    this.isPaid = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.notes = '',
  })  : checklist = checklist ??
            {
              'Documento / Chave': true,
              'Estepe / Macaco': true,
              'Sem avarias externas': false,
              'Combustível acima de 1/4': true,
            },
        items = items ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);
  double get total => (subtotal - discount).clamp(0.0, double.infinity);

  ServiceOrder copyWith({
    OrderStatus? status,
    String? complaint,
    String? diagnosis,
    Map<String, bool>? checklist,
    List<OrderLineItem>? items,
    double? discount,
    String? paymentMethod,
    bool? isPaid,
    DateTime? updatedAt,
    String? notes,
  }) =>
      ServiceOrder(
        id: id,
        number: number,
        customerId: customerId,
        vehicleId: vehicleId,
        status: status ?? this.status,
        complaint: complaint ?? this.complaint,
        diagnosis: diagnosis ?? this.diagnosis,
        checklist: checklist ?? this.checklist,
        items: items ?? this.items,
        discount: discount ?? this.discount,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        isPaid: isPaid ?? this.isPaid,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'number': number,
        'customerId': customerId,
        'vehicleId': vehicleId,
        'status': status.name,
        'complaint': complaint,
        'diagnosis': diagnosis,
        'checklist': checklist,
        'items': items.map((e) => e.toJson()).toList(),
        'discount': discount,
        'paymentMethod': paymentMethod,
        'isPaid': isPaid,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'notes': notes,
      };

  factory ServiceOrder.fromJson(Map<String, dynamic> json) => ServiceOrder(
        id: json['id'] ?? '',
        number: (json['number'] ?? 1) as int,
        customerId: json['customerId'] ?? '',
        vehicleId: json['vehicleId'] ?? '',
        status: OrderStatus.fromString(json['status'] ?? ''),
        complaint: json['complaint'] ?? '',
        diagnosis: json['diagnosis'] ?? '',
        checklist: Map<String, bool>.from(json['checklist'] ?? {}),
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        discount: (json['discount'] ?? 0).toDouble(),
        paymentMethod: json['paymentMethod'] ?? 'PIX',
        isPaid: json['isPaid'] ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
        notes: json['notes'] ?? '',
      );
}

class Appointment {
  final String id;
  final String customerId;
  final String vehicleId;
  final DateTime dateTime;
  final String serviceSummary;
  final String status; // Agendado, Confirmado, Concluído, Cancelado
  final String notes;

  Appointment({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.dateTime,
    required this.serviceSummary,
    this.status = 'Agendado',
    this.notes = '',
  });

  Appointment copyWith({String? status, DateTime? dateTime, String? notes}) =>
      Appointment(
        id: id,
        customerId: customerId,
        vehicleId: vehicleId,
        dateTime: dateTime ?? this.dateTime,
        serviceSummary: serviceSummary,
        status: status ?? this.status,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerId': customerId,
        'vehicleId': vehicleId,
        'dateTime': dateTime.toIso8601String(),
        'serviceSummary': serviceSummary,
        'status': status,
        'notes': notes,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] ?? '',
        customerId: json['customerId'] ?? '',
        vehicleId: json['vehicleId'] ?? '',
        dateTime: DateTime.tryParse(json['dateTime'] ?? '') ?? DateTime.now(),
        serviceSummary: json['serviceSummary'] ?? '',
        status: json['status'] ?? 'Agendado',
        notes: json['notes'] ?? '',
      );
}

class FinancialTransaction {
  final String id;
  final String title;
  final bool isIncome;
  final String category;
  final double amount;
  final String paymentMethod;
  final DateTime date;
  final String? orderId;

  FinancialTransaction({
    required this.id,
    required this.title,
    required this.isIncome,
    required this.category,
    required this.amount,
    this.paymentMethod = 'PIX',
    DateTime? date,
    this.orderId,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isIncome': isIncome,
        'category': category,
        'amount': amount,
        'paymentMethod': paymentMethod,
        'date': date.toIso8601String(),
        'orderId': orderId,
      };

  factory FinancialTransaction.fromJson(Map<String, dynamic> json) =>
      FinancialTransaction(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        isIncome: json['isIncome'] ?? true,
        category: json['category'] ?? 'Serviços',
        amount: (json['amount'] ?? 0).toDouble(),
        paymentMethod: json['paymentMethod'] ?? 'PIX',
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
        orderId: json['orderId'],
      );
}

class GarageSettings {
  final String garageName;
  final String cnpj;
  final String phone;
  final String address;
  final String mechanicName;

  GarageSettings({
    this.garageName = 'TorqueGarageCar Oficina Mecânica',
    this.cnpj = '00.000.000/0001-00',
    this.phone = '(11) 99999-9999',
    this.address = 'Av. Automotiva, 1000 - Centro',
    this.mechanicName = 'Chefe de Oficina',
  });

  Map<String, dynamic> toJson() => {
        'garageName': garageName,
        'cnpj': cnpj,
        'phone': phone,
        'address': address,
        'mechanicName': mechanicName,
      };

  factory GarageSettings.fromJson(Map<String, dynamic> json) => GarageSettings(
        garageName: json['garageName'] ?? 'TorqueGarageCar Oficina Mecânica',
        cnpj: json['cnpj'] ?? '',
        phone: json['phone'] ?? '',
        address: json['address'] ?? '',
        mechanicName: json['mechanicName'] ?? '',
      );
}

String encodeList<T>(List<T> items, Map<String, dynamic> Function(T) toJson) {
  return jsonEncode(items.map(toJson).toList());
}
