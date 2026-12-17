import 'package:flutter/material.dart';
import 'screens/clients_vehicles_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_services_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/schedule_finance_screen.dart';
import 'screens/settings_screen.dart';
import 'state/garage_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TorqueGarageCarApp());
}

class TorqueGarageCarApp extends StatefulWidget {
  const TorqueGarageCarApp({super.key});

  @override
  State<TorqueGarageCarApp> createState() => _TorqueGarageCarAppState();
}

class _TorqueGarageCarAppState extends State<TorqueGarageCarApp> {
  final GarageStore _store = GarageStore();

  @override
  void initState() {
    super.initState();
    _store.init();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TorqueGarageCar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFFF8C00),
        scaffoldBackgroundColor: const Color(0xFF121417),
        cardTheme: const CardThemeData(
          color: Color(0xFF1C1F24),
          elevation: 2,
        ),
      ),
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (!_store.isLoaded) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return _HomeShell(store: _store);
        },
      ),
    );
  }
}

class _HomeShell extends StatefulWidget {
  final GarageStore store;

  const _HomeShell({required this.store});

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        store: widget.store,
        onOpenNewOrder: () => openOrderForm(context, widget.store),
        onGoToOrders: () => setState(() => _index = 1),
        onGoToInventory: () => setState(() => _index = 3),
      ),
      OrdersScreen(store: widget.store),
      ClientsVehiclesScreen(store: widget.store),
      InventoryServicesScreen(store: widget.store),
      ScheduleFinanceScreen(store: widget.store),
    ];

    const titles = [
      'TorqueGarageCar',
      'Ordens de Serviço',
      'Clientes & Veículos',
      'Peças & Serviços',
      'Agenda & Financeiro',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index], style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Configurações',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SettingsScreen(store: widget.store)),
            ),
          ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'OS'),
          NavigationDestination(icon: Icon(Icons.directions_car), label: 'Clientes'),
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Estoque'),
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Agenda/Fin'),
        ],
      ),
    );
  }
}
