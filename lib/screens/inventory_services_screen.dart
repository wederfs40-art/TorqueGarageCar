import 'package:flutter/material.dart';
import '../models/garage_models.dart';
import '../state/garage_store.dart';
import '../utils/formatters.dart';

class InventoryServicesScreen extends StatefulWidget {
  final GarageStore store;

  const InventoryServicesScreen({super.key, required this.store});

  @override
  State<InventoryServicesScreen> createState() => _InventoryServicesScreenState();
}

class _InventoryServicesScreenState extends State<InventoryServicesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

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

  Future<void> _showPartDialog([PartItem? existing]) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Geral');
    final qtyCtrl = TextEditingController(text: (existing?.quantity ?? 0).toString());
    final minCtrl = TextEditingController(text: (existing?.minQuantity ?? 2).toString());
    final costCtrl = TextEditingController(text: (existing?.costPrice ?? 0).toStringAsFixed(2));
    final saleCtrl = TextEditingController(text: (existing?.salePrice ?? 0).toStringAsFixed(2));

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Nova Peça' : 'Editar Peça'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Código *')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nome da Peça *')),
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Categoria')),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantidade')),
              TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Estoque Mínimo')),
              TextField(controller: costCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Preço de Custo (R\$)')),
              TextField(controller: saleCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Preço de Venda (R\$)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.savePart(PartItem(
                id: existing?.id ?? 'p_${DateTime.now().millisecondsSinceEpoch}',
                code: codeCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                category: catCtrl.text.trim(),
                quantity: int.tryParse(qtyCtrl.text.trim()) ?? 0,
                minQuantity: int.tryParse(minCtrl.text.trim()) ?? 2,
                costPrice: double.tryParse(costCtrl.text.replaceAll(',', '.')) ?? 0,
                salePrice: double.tryParse(saleCtrl.text.replaceAll(',', '.')) ?? 0,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showServiceDialog([ServiceItem? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final priceCtrl = TextEditingController(text: (existing?.defaultPrice ?? 0).toStringAsFixed(2));
    final minCtrl = TextEditingController(text: (existing?.estimatedMinutes ?? 60).toString());

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Novo Serviço' : 'Editar Serviço'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nome do Serviço *')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Descrição')),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Valor Padrão (R\$)')),
              TextField(controller: minCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Tempo Estimado (min)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await widget.store.saveService(ServiceItem(
                id: existing?.id ?? 's_${DateTime.now().millisecondsSinceEpoch}',
                name: nameCtrl.text.trim(),
                description: descCtrl.text.trim(),
                defaultPrice: double.tryParse(priceCtrl.text.replaceAll(',', '.')) ?? 0,
                estimatedMinutes: int.tryParse(minCtrl.text.trim()) ?? 60,
              ));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TabBar(
            controller: _tabCtrl,
            tabs: const [
              Tab(icon: Icon(Icons.inventory_2), text: 'Estoque de Peças'),
              Tab(icon: Icon(Icons.handyman), text: 'Serviços'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.store.parts.length,
                  itemBuilder: (_, i) {
                    final p = widget.store.parts[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.inventory_2,
                          color: p.isLowStock ? Colors.amber : Colors.lightBlueAccent,
                        ),
                        title: Text(p.name),
                        subtitle: Text('${p.code} • Venda: ${formatCurrency(p.salePrice)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => widget.store.adjustPartStock(p.id, -1),
                            ),
                            Text(
                              '${p.quantity}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: p.isLowStock ? Colors.amber : null,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => widget.store.adjustPartStock(p.id, 1),
                            ),
                          ],
                        ),
                        onTap: () => _showPartDialog(p),
                      ),
                    );
                  },
                ),
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.store.services.length,
                  itemBuilder: (_, i) {
                    final s = widget.store.services[i];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.handyman, color: Color(0xFFFF8C00)),
                        title: Text(s.name),
                        subtitle: Text('${s.estimatedMinutes} min • ${s.description}'),
                        trailing: Text(
                          formatCurrency(s.defaultPrice),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _showServiceDialog(s),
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
        onPressed: () => _tabCtrl.index == 0 ? _showPartDialog() : _showServiceDialog(),
        icon: const Icon(Icons.add),
        label: Text(_tabCtrl.index == 0 ? 'Nova Peça' : 'Novo Serviço'),
      ),
    );
  }
}
