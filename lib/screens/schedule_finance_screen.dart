import 'package:flutter/material.dart';
import '../models/garage_models.dart';
import '../state/garage_store.dart';
import '../utils/formatters.dart';

class ScheduleFinanceScreen extends StatefulWidget {
  final GarageStore store;

  const ScheduleFinanceScreen({super.key, required this.store});

  @override
  State<ScheduleFinanceScreen> createState() => _ScheduleFinanceScreenState();
}

class _ScheduleFinanceScreenState extends State<ScheduleFinanceScreen>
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

  Future<void> _showAppointmentDialog() async {
    if (widget.store.customers.isEmpty || widget.store.vehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre um cliente e veículo primeiro.')),
      );
      return;
    }
    String customerId = widget.store.customers.first.id;
    var custVehicles = widget.store.vehiclesForCustomer(customerId);
    String vehicleId = custVehicles.isNotEmpty ? custVehicles.first.id : widget.store.vehicles.first.id;
    DateTime selectedDate = DateTime.now().add(const Duration(hours: 2));
    final summaryCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Novo Agendamento'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: customerId,
                  decoration: const InputDecoration(labelText: 'Cliente'),
                  items: widget.store.customers
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    final vs = widget.store.vehiclesForCustomer(v);
                    setDialogState(() {
                      customerId = v;
                      vehicleId = vs.isNotEmpty ? vs.first.id : '';
                    });
                  },
                ),
                DropdownButtonFormField<String>(
                  initialValue: widget.store.vehiclesForCustomer(customerId).any((v) => v.id == vehicleId)
                      ? vehicleId
                      : null,
                  decoration: const InputDecoration(labelText: 'Veículo'),
                  items: widget.store
                      .vehiclesForCustomer(customerId)
                      .map((v) => DropdownMenuItem(value: v.id, child: Text(v.displayName)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => vehicleId = v ?? ''),
                ),
                TextField(
                  controller: summaryCtrl,
                  decoration: const InputDecoration(labelText: 'Serviço Previsto *'),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Data/Hora: ${formatDateTime(selectedDate)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (d != null && ctx.mounted) {
                      final t = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selectedDate),
                      );
                      if (t != null) {
                        setDialogState(() {
                          selectedDate = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                if (summaryCtrl.text.trim().isEmpty || vehicleId.isEmpty) return;
                await widget.store.saveAppointment(Appointment(
                  id: 'ap_${DateTime.now().millisecondsSinceEpoch}',
                  customerId: customerId,
                  vehicleId: vehicleId,
                  dateTime: selectedDate,
                  serviceSummary: summaryCtrl.text.trim(),
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Agendar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTransactionDialog() async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    bool isIncome = true;
    String paymentMethod = 'PIX';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Novo Lançamento'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Entrada')),
                    ButtonSegment(value: false, label: Text('Saída')),
                  ],
                  selected: {isIncome},
                  onSelectionChanged: (s) => setDialogState(() => isIncome = s.first),
                ),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Descrição *')),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Valor (R\$) *'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: paymentMethod,
                  decoration: const InputDecoration(labelText: 'Forma de Pagamento'),
                  items: const ['PIX', 'Cartão', 'Dinheiro', 'Boleto']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => paymentMethod = v ?? 'PIX'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () async {
                final val = double.tryParse(amountCtrl.text.replaceAll(',', '.')) ?? 0;
                if (titleCtrl.text.trim().isEmpty || val <= 0) return;
                await widget.store.addTransaction(FinancialTransaction(
                  id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
                  title: titleCtrl.text.trim(),
                  isIncome: isIncome,
                  category: isIncome ? 'Receita Avulsa' : 'Despesa',
                  amount: val,
                  paymentMethod: paymentMethod,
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
    return Scaffold(
      body: Column(
        children: [
          TabBar(
            controller: _tabCtrl,
            tabs: const [
              Tab(icon: Icon(Icons.calendar_month), text: 'Agendamentos'),
              Tab(icon: Icon(Icons.attach_money), text: 'Financeiro'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.store.appointments.length,
                  itemBuilder: (_, i) {
                    final a = widget.store.appointments[i];
                    final c = widget.store.customerById(a.customerId);
                    final v = widget.store.vehicleById(a.vehicleId);
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.event, color: Colors.lightBlueAccent),
                        title: Text(a.serviceSummary),
                        subtitle: Text('${v?.displayName ?? 'Veículo'} • ${c?.name ?? 'Cliente'}\n${formatDateTime(a.dateTime)}'),
                        isThreeLine: true,
                        trailing: Chip(label: Text(a.status, style: const TextStyle(fontSize: 11))),
                      ),
                    );
                  },
                ),
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            color: Colors.green.withValues(alpha: 0.12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  const Text('Entradas', style: TextStyle(fontSize: 12)),
                                  Text(
                                    formatCurrency(widget.store.totalIncome),
                                    style: const TextStyle(
                                      color: Colors.greenAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Card(
                            color: Colors.red.withValues(alpha: 0.12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                children: [
                                  const Text('Saídas', style: TextStyle(fontSize: 12)),
                                  Text(
                                    formatCurrency(widget.store.totalExpense),
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...widget.store.transactions.map(
                      (t) => Card(
                        child: ListTile(
                          leading: Icon(
                            t.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                            color: t.isIncome ? Colors.greenAccent : Colors.redAccent,
                          ),
                          title: Text(t.title),
                          subtitle: Text('${t.paymentMethod} • ${formatDate(t.date)}'),
                          trailing: Text(
                            '${t.isIncome ? '+' : '-'} ${formatCurrency(t.amount)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: t.isIncome ? Colors.greenAccent : Colors.redAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tabCtrl.index == 0 ? _showAppointmentDialog() : _showTransactionDialog(),
        icon: const Icon(Icons.add),
        label: Text(_tabCtrl.index == 0 ? 'Agendar' : 'Lançar'),
      ),
    );
  }
}
