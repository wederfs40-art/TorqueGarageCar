import 'package:flutter/material.dart';
import '../state/garage_store.dart';
import '../utils/formatters.dart';

class DashboardScreen extends StatelessWidget {
  final GarageStore store;
  final VoidCallback onOpenNewOrder;
  final VoidCallback onGoToOrders;
  final VoidCallback onGoToInventory;

  const DashboardScreen({
    super.key,
    required this.store,
    required this.onOpenNewOrder,
    required this.onGoToOrders,
    required this.onGoToInventory,
  });

  @override
  Widget build(BuildContext context) {
    final openOrders = store.openOrders;
    final lowStock = store.lowStockParts;
    final todayAppointments = store.appointments.where((a) {
      final now = DateTime.now();
      return a.dateTime.year == now.year &&
          a.dateTime.month == now.month &&
          a.dateTime.day == now.day;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.build_circle, color: Color(0xFFFF8C00), size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.settings.garageName,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Gestão Automotiva Completa',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: onOpenNewOrder,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Nova OS'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _KpiCard(
              title: 'OS em Aberto',
              value: '${openOrders.length}',
              icon: Icons.assignment,
              color: const Color(0xFFFF8C00),
              onTap: onGoToOrders,
            ),
            _KpiCard(
              title: 'Saldo em Caixa',
              value: formatCurrency(store.balance),
              icon: Icons.account_balance_wallet,
              color: store.balance >= 0 ? Colors.greenAccent : Colors.redAccent,
            ),
            _KpiCard(
              title: 'Agendados Hoje',
              value: '${todayAppointments.length}',
              icon: Icons.calendar_today,
              color: Colors.lightBlueAccent,
            ),
            _KpiCard(
              title: 'Estoque Baixo',
              value: '${lowStock.length}',
              icon: Icons.warning_amber_rounded,
              color: lowStock.isEmpty ? Colors.grey : Colors.amber,
              onTap: onGoToInventory,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Ordens de Serviço Ativas',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            TextButton(onPressed: onGoToOrders, child: const Text('Ver todas')),
          ],
        ),
        if (openOrders.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('Nenhuma OS em aberto no momento.'),
            ),
          )
        else
          ...openOrders.take(5).map((os) {
            final customer = store.customerById(os.customerId);
            final vehicle = store.vehicleById(os.vehicleId);
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFFF8C00).withValues(alpha: 0.2),
                  child: Text(
                    '#${os.number}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF8C00),
                    ),
                  ),
                ),
                title: Text(vehicle?.displayName ?? 'Veículo'),
                subtitle: Text('${customer?.name ?? 'Cliente'} • ${os.status.label}'),
                trailing: Text(
                  formatCurrency(os.total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: onGoToOrders,
              ),
            );
          }),
        if (lowStock.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Alertas de Estoque',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amber),
          ),
          const SizedBox(height: 8),
          ...lowStock.map(
            (p) => Card(
              color: Colors.amber.withValues(alpha: 0.08),
              child: ListTile(
                leading: const Icon(Icons.inventory_2, color: Colors.amber),
                title: Text(p.name),
                subtitle: Text('Código: ${p.code} • Mínimo: ${p.minQuantity}'),
                trailing: Text(
                  '${p.quantity} un.',
                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                ),
                onTap: onGoToInventory,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                  Icon(icon, color: color, size: 20),
                ],
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
