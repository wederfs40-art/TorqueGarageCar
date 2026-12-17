import 'package:flutter/material.dart';
import '../models/garage_models.dart';
import '../state/garage_store.dart';

class SettingsScreen extends StatefulWidget {
  final GarageStore store;

  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _cnpjCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addrCtrl;
  late TextEditingController _mechCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    _nameCtrl = TextEditingController(text: s.garageName);
    _cnpjCtrl = TextEditingController(text: s.cnpj);
    _phoneCtrl = TextEditingController(text: s.phone);
    _addrCtrl = TextEditingController(text: s.address);
    _mechCtrl = TextEditingController(text: s.mechanicName);
  }

  Future<void> _save() async {
    await widget.store.saveSettings(GarageSettings(
      garageName: _nameCtrl.text.trim(),
      cnpj: _cnpjCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addrCtrl.text.trim(),
      mechanicName: _mechCtrl.text.trim(),
    ));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configurações salvas com sucesso!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações da Oficina')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nome da Oficina', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _cnpjCtrl, decoration: const InputDecoration(labelText: 'CNPJ', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Telefone / WhatsApp', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _addrCtrl, decoration: const InputDecoration(labelText: 'Endereço', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _mechCtrl, decoration: const InputDecoration(labelText: 'Responsável Técnico', border: OutlineInputBorder())),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Salvar Configurações'),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () async {
              await widget.store.resetDemoData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Dados de demonstração restaurados.')),
                );
              }
            },
            icon: const Icon(Icons.restore),
            label: const Text('Restaurar Dados de Demonstração'),
          ),
        ],
      ),
    );
  }
}
