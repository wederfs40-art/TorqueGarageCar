import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/garage_models.dart';

class GarageStore extends ChangeNotifier {
  static const _kCustomersKey = 'tgc_customers_v1';
  static const _kVehiclesKey = 'tgc_vehicles_v1';
  static const _kPartsKey = 'tgc_parts_v1';
  static const _kServicesKey = 'tgc_services_v1';
  static const _kOrdersKey = 'tgc_orders_v1';
  static const _kAppointmentsKey = 'tgc_appointments_v1';
  static const _kTransactionsKey = 'tgc_transactions_v1';
  static const _kSettingsKey = 'tgc_settings_v1';

  bool _loaded = false;
  bool get isLoaded => _loaded;

  List<Customer> customers = [];
  List<Vehicle> vehicles = [];
  List<PartItem> parts = [];
  List<ServiceItem> services = [];
  List<ServiceOrder> orders = [];
  List<Appointment> appointments = [];
  List<FinancialTransaction> transactions = [];
  GarageSettings settings = GarageSettings();

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_kCustomersKey)) {
      _seedDemoData();
      await _saveAll(prefs);
    } else {
      _loadFromPrefs(prefs);
    }
    _loaded = true;
    notifyListeners();
  }

  void _loadFromPrefs(SharedPreferences prefs) {
    customers = _decodeList(prefs.getString(_kCustomersKey), Customer.fromJson);
    vehicles = _decodeList(prefs.getString(_kVehiclesKey), Vehicle.fromJson);
    parts = _decodeList(prefs.getString(_kPartsKey), PartItem.fromJson);
    services = _decodeList(prefs.getString(_kServicesKey), ServiceItem.fromJson);
    orders = _decodeList(prefs.getString(_kOrdersKey), ServiceOrder.fromJson);
    appointments = _decodeList(prefs.getString(_kAppointmentsKey), Appointment.fromJson);
    transactions = _decodeList(prefs.getString(_kTransactionsKey), FinancialTransaction.fromJson);
    final settingsStr = prefs.getString(_kSettingsKey);
    if (settingsStr != null) {
      settings = GarageSettings.fromJson(jsonDecode(settingsStr));
    }
  }

  List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) fromJson) {
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _saveAll([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_kCustomersKey, encodeList(customers, (e) => e.toJson()));
    await prefs.setString(_kVehiclesKey, encodeList(vehicles, (e) => e.toJson()));
    await prefs.setString(_kPartsKey, encodeList(parts, (e) => e.toJson()));
    await prefs.setString(_kServicesKey, encodeList(services, (e) => e.toJson()));
    await prefs.setString(_kOrdersKey, encodeList(orders, (e) => e.toJson()));
    await prefs.setString(_kAppointmentsKey, encodeList(appointments, (e) => e.toJson()));
    await prefs.setString(_kTransactionsKey, encodeList(transactions, (e) => e.toJson()));
    await prefs.setString(_kSettingsKey, jsonEncode(settings.toJson()));
  }

  Future<void> resetDemoData() async {
    _seedDemoData();
    await _saveAll();
    notifyListeners();
  }

  void _seedDemoData() {
    final now = DateTime.now();
    customers = [
      Customer(
        id: 'c1',
        name: 'Carlos Eduardo Silva',
        phone: '(11) 98765-4321',
        document: '123.456.789-00',
        email: 'carlos@email.com',
        address: 'Rua das Oficinas, 120',
      ),
      Customer(
        id: 'c2',
        name: 'Mariana Costa Oliveira',
        phone: '(11) 97654-3210',
        document: '987.654.321-11',
        email: 'mariana@email.com',
        address: 'Av. Brasil, 450',
      ),
    ];

    vehicles = [
      Vehicle(
        id: 'v1',
        customerId: 'c1',
        plate: 'ABC-1D23',
        brand: 'Volkswagen',
        model: 'Golf TSI',
        year: '2020',
        color: 'Cinza',
        mileage: 48500,
      ),
      Vehicle(
        id: 'v2',
        customerId: 'c2',
        plate: 'XYZ-9K88',
        brand: 'Toyota',
        model: 'Corolla XEi',
        year: '2022',
        color: 'Branco',
        mileage: 31200,
      ),
    ];

    parts = [
      PartItem(
        id: 'p1',
        code: 'OL-5W30',
        name: 'Óleo Sintético 5W30 (Litro)',
        category: 'Lubrificantes',
        quantity: 24,
        minQuantity: 6,
        costPrice: 38.0,
        salePrice: 65.0,
      ),
      PartItem(
        id: 'p2',
        code: 'FL-001',
        name: 'Filtro de Óleo Bosch',
        category: 'Filtros',
        quantity: 12,
        minQuantity: 4,
        costPrice: 25.0,
        salePrice: 49.9,
      ),
      PartItem(
        id: 'p3',
        code: 'PF-204',
        name: 'Jogo Pastilha de Freio Dianteira',
        category: 'Freios',
        quantity: 2,
        minQuantity: 3,
        costPrice: 140.0,
        salePrice: 260.0,
      ),
    ];

    services = [
      ServiceItem(
        id: 's1',
        name: 'Troca de Óleo e Filtro',
        description: 'Substituição de óleo do motor e filtro de óleo + inspeção.',
        defaultPrice: 120.0,
        estimatedMinutes: 45,
      ),
      ServiceItem(
        id: 's2',
        name: 'Alinhamento e Balanceamento 3D',
        description: 'Alinhamento computadorizado e balanceamento das 4 rodas.',
        defaultPrice: 160.0,
        estimatedMinutes: 60,
      ),
      ServiceItem(
        id: 's3',
        name: 'Revisão Sistema de Freios',
        description: 'Limpeza, inspeção de discos, pastilhas e fluido.',
        defaultPrice: 180.0,
        estimatedMinutes: 90,
      ),
    ];

    orders = [
      ServiceOrder(
        id: 'os1',
        number: 1001,
        customerId: 'c1',
        vehicleId: 'v1',
        status: OrderStatus.emExecucao,
        complaint: 'Revisão periódica de 50.000 km e ruído leve ao frear.',
        diagnosis: 'Óleo vencido e pastilhas dianteiras no limite.',
        items: [
          OrderLineItem(id: 'li1', name: 'Óleo Sintético 5W30 (Litro)', isPart: true, quantity: 4, unitPrice: 65.0, partId: 'p1'),
          OrderLineItem(id: 'li2', name: 'Filtro de Óleo Bosch', isPart: true, quantity: 1, unitPrice: 49.9, partId: 'p2'),
          OrderLineItem(id: 'li3', name: 'Troca de Óleo e Filtro', isPart: false, quantity: 1, unitPrice: 120.0),
        ],
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ServiceOrder(
        id: 'os2',
        number: 1002,
        customerId: 'c2',
        vehicleId: 'v2',
        status: OrderStatus.finalizada,
        complaint: 'Puxando direção para a direita.',
        diagnosis: 'Desalinhamento dianteiro.',
        items: [
          OrderLineItem(id: 'li4', name: 'Alinhamento e Balanceamento 3D', isPart: false, quantity: 1, unitPrice: 160.0),
        ],
        paymentMethod: 'PIX',
        isPaid: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];

    appointments = [
      Appointment(
        id: 'a1',
        customerId: 'c2',
        vehicleId: 'v2',
        dateTime: DateTime(now.year, now.month, now.day, 14, 30),
        serviceSummary: 'Revisão de Freios',
        status: 'Confirmado',
      ),
    ];

    transactions = [
      FinancialTransaction(
        id: 't1',
        title: 'OS #1002 - Toyota Corolla (Mariana)',
        isIncome: true,
        category: 'Ordem de Serviço',
        amount: 160.0,
        paymentMethod: 'PIX',
        date: now.subtract(const Duration(days: 1)),
        orderId: 'os2',
      ),
      FinancialTransaction(
        id: 't2',
        title: 'Compra de Filtros e Lubrificantes',
        isIncome: false,
        category: 'Estoque / Peças',
        amount: 320.0,
        paymentMethod: 'Boleto',
        date: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  // Helpers
  Customer? customerById(String id) => customers.where((c) => c.id == id).firstOrNull;
  Vehicle? vehicleById(String id) => vehicles.where((v) => v.id == id).firstOrNull;
  List<Vehicle> vehiclesForCustomer(String customerId) =>
      vehicles.where((v) => v.customerId == customerId).toList();

  int get nextOrderNumber =>
      orders.isEmpty ? 1001 : orders.map((o) => o.number).reduce((a, b) => a > b ? a : b) + 1;

  List<ServiceOrder> get openOrders => orders
      .where((o) => o.status != OrderStatus.entregue && o.status != OrderStatus.finalizada)
      .toList();

  List<PartItem> get lowStockParts => parts.where((p) => p.isLowStock).toList();

  double get totalIncome =>
      transactions.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);

  double get totalExpense =>
      transactions.where((t) => !t.isIncome).fold(0.0, (s, t) => s + t.amount);

  double get balance => totalIncome - totalExpense;

  // CRUD Customers
  Future<void> saveCustomer(Customer customer) async {
    final idx = customers.indexWhere((c) => c.id == customer.id);
    if (idx >= 0) {
      customers[idx] = customer;
    } else {
      customers.insert(0, customer);
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteCustomer(String id) async {
    customers.removeWhere((c) => c.id == id);
    await _saveAll();
    notifyListeners();
  }

  // CRUD Vehicles
  Future<void> saveVehicle(Vehicle vehicle) async {
    final idx = vehicles.indexWhere((v) => v.id == vehicle.id);
    if (idx >= 0) {
      vehicles[idx] = vehicle;
    } else {
      vehicles.insert(0, vehicle);
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteVehicle(String id) async {
    vehicles.removeWhere((v) => v.id == id);
    await _saveAll();
    notifyListeners();
  }

  // CRUD Parts
  Future<void> savePart(PartItem part) async {
    final idx = parts.indexWhere((p) => p.id == part.id);
    if (idx >= 0) {
      parts[idx] = part;
    } else {
      parts.insert(0, part);
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> adjustPartStock(String partId, int delta) async {
    final idx = parts.indexWhere((p) => p.id == partId);
    if (idx < 0) return;
    final current = parts[idx];
    final nextQty = (current.quantity + delta).clamp(0, 999999);
    parts[idx] = current.copyWith(quantity: nextQty);
    await _saveAll();
    notifyListeners();
  }

  Future<void> deletePart(String id) async {
    parts.removeWhere((p) => p.id == id);
    await _saveAll();
    notifyListeners();
  }

  // CRUD Services
  Future<void> saveService(ServiceItem service) async {
    final idx = services.indexWhere((s) => s.id == service.id);
    if (idx >= 0) {
      services[idx] = service;
    } else {
      services.insert(0, service);
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteService(String id) async {
    services.removeWhere((s) => s.id == id);
    await _saveAll();
    notifyListeners();
  }

  // CRUD Orders
  Future<void> saveOrder(ServiceOrder order, {bool deductStock = false}) async {
    final idx = orders.indexWhere((o) => o.id == order.id);
    final wasPaid = idx >= 0 ? orders[idx].isPaid : false;

    if (idx >= 0) {
      orders[idx] = order;
    } else {
      orders.insert(0, order);
    }

    if (deductStock) {
      for (final item in order.items) {
        if (item.isPart && item.partId != null) {
          final pIdx = parts.indexWhere((p) => p.id == item.partId);
          if (pIdx >= 0) {
            final p = parts[pIdx];
            parts[pIdx] = p.copyWith(quantity: (p.quantity - item.quantity).clamp(0, 999999));
          }
        }
      }
    }

    if (order.isPaid && !wasPaid) {
      final vehicle = vehicleById(order.vehicleId);
      final customer = customerById(order.customerId);
      transactions.insert(
        0,
        FinancialTransaction(
          id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
          title: 'OS #${order.number} - ${vehicle?.model ?? 'Veículo'} (${customer?.name.split(' ').first ?? 'Cliente'})',
          isIncome: true,
          category: 'Ordem de Serviço',
          amount: order.total,
          paymentMethod: order.paymentMethod,
          orderId: order.id,
        ),
      );
    }

    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteOrder(String id) async {
    orders.removeWhere((o) => o.id == id);
    await _saveAll();
    notifyListeners();
  }

  // CRUD Appointments
  Future<void> saveAppointment(Appointment appointment) async {
    final idx = appointments.indexWhere((a) => a.id == appointment.id);
    if (idx >= 0) {
      appointments[idx] = appointment;
    } else {
      appointments.insert(0, appointment);
    }
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteAppointment(String id) async {
    appointments.removeWhere((a) => a.id == id);
    await _saveAll();
    notifyListeners();
  }

  // CRUD Transactions
  Future<void> addTransaction(FinancialTransaction tx) async {
    transactions.insert(0, tx);
    await _saveAll();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    transactions.removeWhere((t) => t.id == id);
    await _saveAll();
    notifyListeners();
  }

  // Settings
  Future<void> saveSettings(GarageSettings newSettings) async {
    settings = newSettings;
    await _saveAll();
    notifyListeners();
  }
}
