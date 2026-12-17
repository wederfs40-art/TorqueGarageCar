import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/garage_models.dart';
import '../state/garage_store.dart';
import '../utils/formatters.dart';

class OrdersScreen extends StatefulWidget {
  final GarageStore store;

  const OrdersScreen({super.key, required this.store});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _search = '';
  OrderStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.store.orders.where((os) {
      if (_statusFilter != null && os.status != _statusFilter) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      final customer = widget.store.customerById(os.customerId)?.name.toLowerCase() ?? '';
      final vehicle = widget.store.vehicleById(os.vehicleId)?.displayName.toLowerCase() ?? '';
      return os.number.toString().contains(q) || customer.contains(q) || vehicle.contains(q);
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar por nº OS, placa ou cliente...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text('Todas'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                ),
                ...OrderStatus.values.map(
                  (st) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(st.label),
                      selected: _statusFilter == st,
                      onSelected: (_) => setState(() => _statusFilter = st),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Nenhuma Ordem de Serviço encontrada.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final os = filtered[i];
                      final customer = widget.store.customerById(os.customerId);
                      final vehicle = widget.store.vehicleById(os.vehicleId);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Row(
                            children: [
                              Text(
                                'OS #${os.number}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 8),
                              _StatusBadge(status: os.status),
                              const Spacer(),
                              if (os.isPaid)
                                const Icon(Icons.check_circle, color: Colors.greenAccent, size: 18),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('${vehicle?.displayName ?? 'Veículo'} • ${customer?.name ?? 'Cliente'}'),
                              Text(
                                os.complaint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey[400], fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    formatDate(os.createdAt),
                                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                                  ),
                                  Text(
                                    formatCurrency(os.total),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFFF8C00),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () => openOrderForm(context, widget.store, existing: os),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openOrderForm(context, widget.store),
        icon: const Icon(Icons.add),
        label: const Text('Nova OS'),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color = switch (status) {
      OrderStatus.orcamento => Colors.blueAccent,
      OrderStatus.aguardandoPecas => Colors.amber,
      OrderStatus.emExecucao => const Color(0xFFFF8C00),
      OrderStatus.finalizada => Colors.greenAccent,
      OrderStatus.entregue => Colors.tealAccent,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(status.label, style: TextStyle(fontSize: 11, color: color)),
    );
  }
}

Future<void> openOrderForm(
  BuildContext context,
  GarageStore store, {
  ServiceOrder? existing,
}) async {
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => _OrderFormPage(store: store, existing: existing),
    ),
  );
}

class _OrderFormPage extends StatefulWidget {
  final GarageStore store;
  final ServiceOrder? existing;

  const _OrderFormPage({required this.store, this.existing});

  @override
  State<_OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<_OrderFormPage> {
  late String _customerId;
  late String _vehicleId;
  late OrderStatus _status;
  late TextEditingController _complaintCtrl;
  late TextEditingController _diagnosisCtrl;
  late TextEditingController _discountCtrl;
  late Map<String, bool> _checklist;
  late List<OrderLineItem> _items;
  late String _paymentMethod;
  late bool _isPaid;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _customerId = e?.customerId ?? (widget.store.customers.isNotEmpty ? widget.store.customers.first.id : '');
    final custVehicles = widget.store.vehiclesForCustomer(_customerId);
    _vehicleId = e?.vehicleId ?? (custVehicles.isNotEmpty ? custVehicles.first.id : '');
    _status = e?.status ?? OrderStatus.orcamento;
    _complaintCtrl = TextEditingController(text: e?.complaint ?? '');
    _diagnosisCtrl = TextEditingController(text: e?.diagnosis ?? '');
    _discountCtrl = TextEditingController(text: (e?.discount ?? 0).toStringAsFixed(2));
    _checklist = Map<String, bool>.from(
      e?.checklist ??
          {
            'Documento / Chave': true,
            'Estepe / Macaco': true,
            'Sem avarias externas': false,
            'Combustível acima de 1/4': true,
          },
    );
    _items = List<OrderLineItem>.from(e?.items ?? []);
    _paymentMethod = e?.paymentMethod ?? 'PIX';
    _isPaid = e?.isPaid ?? false;
  }

  double get _subtotal => _items.fold(0.0, (s, i) => s + i.total);
  double get _discount => double.tryParse(_discountCtrl.text.replaceAll(',', '.')) ?? 0.0;
  double get _total => (_subtotal - _discount).clamp(0.0, double.infinity);

  void _copySummary() {
    final customer = widget.store.customerById(_customerId);
    final vehicle = widget.store.vehicleById(_vehicleId);
    final numOs = widget.existing?.number ?? widget.store.nextOrderNumber;
    final buf = StringBuffer()
      ..writeln('*${widget.store.settings.garageName}*')
      ..writeln('OS #$numOs - ${_status.label}')
      ..writeln('Cliente: ${customer?.name ?? '-'}')
      ..writeln('Veículo: ${vehicle?.displayName ?? '-'}')
      ..writeln('Queixa: ${_complaintCtrl.text}')
      ..writeln('--- Itens ---');
    for (final item in _items) {
      buf.writeln('• ${item.quantity}x ${item.name}: ${formatCurrency(item.total)}');
    }
    if (_discount > 0) buf.writeln('Desconto: -${formatCurrency(_discount)}');
    buf.writeln('*Total: ${formatCurrency(_total)}*');
    Clipboard.setData(ClipboardData(text: buf.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resumo da OS copiado para a área de transferência!')),
    );
  }

  Future<void> _addItemDialog() async {
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text('Adicionar à Ordem de Serviço', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.build, color: Color(0xFFFF8C00)),
              title: const Text('Serviço do Catálogo'),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await showDialog<ServiceItem>(
                  context: context,
                  builder: (dCtx) => SimpleDialog(
                    title: const Text('Selecionar Serviço'),
                    children: widget.store.services
                        .map(
                          (s) => SimpleDialogOption(
                            onPressed: () => Navigator.pop(dCtx, s),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text(s.name)),
                                Text(formatCurrency(s.defaultPrice)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
                if (picked != null) {
                  setState(() {
                    _items.add(OrderLineItem(
                      id: 'li_${DateTime.now().millisecondsSinceEpoch}',
                      name: picked.name,
                      isPart: false,
                      quantity: 1,
                      unitPrice: picked.defaultPrice,
                    ));
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2, color: Colors.lightBlueAccent),
              title: const Text('Peça do Estoque'),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await showDialog<PartItem>(
                  context: context,
                  builder: (dCtx) => SimpleDialog(
                    title: const Text('Selecionar Peça'),
                    children: widget.store.parts
                        .map(
                          (p) => SimpleDialogOption(
                            onPressed: () => Navigator.pop(dCtx, p),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Text('${p.name} (${p.quantity} un.)')),
                                Text(formatCurrency(p.salePrice)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                );
                if (picked != null) {
                  setState(() {
                    _items.add(OrderLineItem(
                      id: 'li_${DateTime.now().millisecondsSinceEpoch}',
                      name: picked.name,
                      isPart: true,
                      quantity: 1,
                      unitPrice: picked.salePrice,
                      partId: picked.id,
                    ));
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_customerId.isEmpty || _vehicleId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre/selecione um cliente e um veículo.')),
      );
      return;
    }
    final order = ServiceOrder(
      id: widget.existing?.id ?? 'os_${DateTime.now().millisecondsSinceEpoch}',
      number: widget.existing?.number ?? widget.store.nextOrderNumber,
      customerId: _customerId,
      vehicleId: _vehicleId,
      status: _status,
      complaint: _complaintCtrl.text.trim(),
      diagnosis: _diagnosisCtrl.text.trim(),
      checklist: _checklist,
      items: _items,
      discount: _discount,
      paymentMethod: _paymentMethod,
      isPaid: _isPaid,
      createdAt: widget.existing?.createdAt,
    );
    await widget.store.saveOrder(order, deductStock: widget.existing == null);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final custVehicles = widget.store.vehiclesForCustomer(_customerId);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Nova Ordem de Serviço' : 'OS #${widget.existing!.number}'),
        actions: [
          IconButton(icon: const Icon(Icons.copy), tooltip: 'Copiar Resumo', onPressed: _copySummary),
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () async {
                await widget.store.deleteOrder(widget.existing!.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _customerId.isEmpty ? null : _customerId,
            decoration: const InputDecoration(labelText: 'Cliente', border: OutlineInputBorder()),
            items: widget.store.customers
                .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                .toList(),
            onChanged: (v) {
              if (v == null) return;
              final vs = widget.store.vehiclesForCustomer(v);
              setState(() {
                _customerId = v;
                _vehicleId = vs.isNotEmpty ? vs.first.id : '';
              });
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: custVehicles.any((v) => v.id == _vehicleId) ? _vehicleId : null,
            decoration: const InputDecoration(labelText: 'Veículo', border: OutlineInputBorder()),
            items: custVehicles
                .map((v) => DropdownMenuItem(value: v.id, child: Text(v.displayName)))
                .toList(),
            onChanged: (v) => setState(() => _vehicleId = v ?? ''),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<OrderStatus>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Status da OS', border: OutlineInputBorder()),
            items: OrderStatus.values
                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                .toList(),
            onChanged: (v) => setState(() => _status = v ?? OrderStatus.orcamento),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _complaintCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Queixa / Solicitação do Cliente',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _diagnosisCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Diagnóstico Técnico',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Checklist de Entrada', style: TextStyle(fontWeight: FontWeight.bold)),
          ..._checklist.keys.map(
            (k) => CheckboxListTile(
              dense: true,
              title: Text(k),
              value: _checklist[k],
              onChanged: (v) => setState(() => _checklist[k] = v ?? false),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Peças e Serviços', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              FilledButton.tonalIcon(
                onPressed: _addItemDialog,
                icon: const Icon(Icons.add),
                label: const Text('Adicionar Item'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._items.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            return Card(
              child: ListTile(
                leading: Icon(item.isPart ? Icons.inventory_2 : Icons.build),
                title: Text(item.name),
                subtitle: Text('${item.quantity}x ${formatCurrency(item.unitPrice)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formatCurrency(item.total), style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => setState(() => _items.removeAt(idx)),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _discountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Desconto (R\$)', border: OutlineInputBorder()),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _paymentMethod,
                  decoration: const InputDecoration(labelText: 'Pagamento', border: OutlineInputBorder()),
                  items: const ['PIX', 'Cartão Crédito', 'Cartão Débito', 'Dinheiro', 'Boleto']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => _paymentMethod = v ?? 'PIX'),
                ),
              ),
            ],
          ),
          SwitchListTile(
            title: const Text('OS Paga (lançar no financeiro)'),
            value: _isPaid,
            onChanged: (v) => setState(() => _isPaid = v),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL DA OS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(
                formatCurrency(_total),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFFF8C00)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: const Text('Salvar Ordem de Serviço'),
          ),
        ],
      ),
    );
  }
}
