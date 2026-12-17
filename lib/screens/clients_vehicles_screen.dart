import 'package:flutter/material.dart';
import '../models/garage_models.dart';
import '../state/garage_store.dart';

class ClientsVehiclesScreen extends StatefulWidget {
  final GarageStore store;

  const ClientsVehiclesScreen({super.key, required this.store});

  @override
  State<ClientsVehiclesScreen> createState() => _ClientsVehiclesScreenState();
}

class _ClientsVehiclesScreenState extends State<ClientsVehiclesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _showCustomerDialog([Customer? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final docCtrl = TextEditingController(text: existing?.document ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Novo Cliente' : 'Editar Cliente'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nome *')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Telefone / WhatsApp *')),
              TextField(controller: docCtrl, decoration: const InputDecoration(labelText: 'CPF / CNPJ')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'E-mail')),
              TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'Endereço')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.saveCustomer(Customer(
                id: existing?.id ?? 'c_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                document: docCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                address: addrCtrl.text.trim(),
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showVehicleDialog([Vehicle? existing]) async {
    if (widget.store.customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre um cliente primeiro.')),
      );
      return;
    }
    String customerId = existing?.customerId ?? widget.store.customers.first.id;
    final plateCtrl = TextEditingController(text: existing?.plate ?? '');
    final brandCtrl = TextEditingController(text: existing?.brand ?? '');
    final modelCtrl = TextEditingController(text: existing?.model ?? '');
    final yearCtrl = TextEditingController(text: existing?.year ?? '');
    final colorCtrl = TextEditingController(text: existing?.color ?? '');
    final kmCtrl = TextEditingController(text: (existing?.mileage ?? 0).toString());

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Novo Veículo' : 'Editar Veículo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: customerId,
                  decoration: const InputDecoration(labelText: 'Proprietário'),
                  items: widget.store.customers
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => customerId = v ?? customerId),
                ),
                TextField(controller: plateCtrl, decoration: const InputDecoration(labelText: 'Placa *')),
                TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: 'Marca *')),
                TextField(controller: modelCtrl, decoration: const InputDecoration(labelText: 'Modelo *')),
                TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Ano')),
                TextField(controller: colorCtrl, decoration: const InputDecoration(labelText: 'Cor')),
                TextField(
                  controller: kmCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quilometragem (km)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                if (plateCtrl.text.trim().isEmpty || modelCtrl.text.trim().isEmpty) return;
                await widget.store.saveVehicle(Vehicle(
                  id: existing?.id ?? 'v_${DateTime.now().millisecondsSinceEpoch}',
                  customerId: customerId,
                  plate: plateCtrl.text.trim().toUpperCase(),
                  brand: brandCtrl.text.trim(),
                  model: modelCtrl.text.trim(),
                  year: yearCtrl.text.trim(),
                  color: colorCtrl.text.trim(),
                  mileage: int.tryParse(kmCtrl.text.trim()) ?? 0,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.toLowerCase();
    final customers = widget.store.customers
        .where((c) => c.name.toLowerCase().contains(q) || c.phone.contains(q))
        .toList();
    final vehicles = widget.store.vehicles
        .where((v) =>
            v.plate.toLowerCase().contains(q) ||
            v.model.toLowerCase().contains(q) ||
            v.brand.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      body: Column(
        children: [
          TabBar(
            controller: _tabCtrl,
            tabs: const [
              Tab(icon: Icon(Icons.people), text: 'Clientes'),
              Tab(icon: Icon(Icons.directions_car), text: 'Veículos'),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: customers.length,
                  itemBuilder: (_, i) {
                    final c = customers[i];
                    final count = widget.store.vehiclesForCustomer(c.id).length;
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(c.name),
                        subtitle: Text('${c.phone} • $count veículo(s)'),
                        onTap: () => _showCustomerDialog(c),
                      ),
                    );
                  },
                ),
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vehicles.length,
                  itemBuilder: (_, i) {
                    final v = vehicles[i];
                    final owner = widget.store.customerById(v.customerId);
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.directions_car)),
                        title: Text(v.displayName),
                        subtitle: Text('${owner?.name ?? 'Sem dono'} • ${v.mileage} km'),
                        onTap: () => _showVehicleDialog(v),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tabCtrl.index == 0 ? _showCustomerDialog() : _showVehicleDialog(),
        icon: const Icon(Icons.add),
        label: Text(_tabCtrl.index == 0 ? 'Novo Cliente' : 'Novo Veículo'),
      ),
    );
  }
}
