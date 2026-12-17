# TorqueGarageCar

Aplicativo completo de gestão para oficinas mecânicas desenvolvido em **Flutter**, com persistência local offline-first (`SharedPreferences` + JSON), interface escura automotiva em Material 3 e fluxo completo de atendimento.

## Funcionalidades

- **Início (Dashboard)**:
  - Indicadores em tempo real: OS em aberto, saldo em caixa, agendamentos do dia e alertas de estoque baixo.
  - Atalhos rápidos para abertura de nova Ordem de Serviço e visualização das OS ativas.
- **Ordens de Serviço (OS)**:
  - Criação e edição completa de OS com numeração automática (`#1001`, `#1002`...).
  - Controle de status: *Orçamento*, *Aguardando Peças*, *Em Execução*, *Finalizada* e *Entregue*.
  - Checklist de entrada do veículo.
  - Adição de peças do estoque (com baixa automática na criação) e serviços do catálogo.
  - Cálculo automático de subtotal, desconto e total, além de registro de pagamento (PIX, Cartão, Dinheiro, Boleto) com lançamento automático no financeiro.
  - Cópia rápida do resumo da OS para envio via WhatsApp.
- **Clientes & Veículos**:
  - Cadastro de clientes (nome, telefone/WhatsApp, CPF/CNPJ, e-mail e endereço).
  - Cadastro de veículos vinculados ao cliente (placa, marca, modelo, ano, cor e quilometragem).
  - Busca rápida por nome, telefone, placa ou modelo.
- **Peças & Serviços**:
  - Controle de estoque de peças com código, categoria, estoque mínimo, preço de custo/venda e ajuste rápido de quantidade (`+` / `-`).
  - Catálogo de serviços com valor padrão e tempo estimado.
- **Agenda & Financeiro**:
  - Agendamento de serviços com seleção de cliente, veículo, data e hora.
  - Fluxo de caixa com resumo de entradas, saídas e lançamentos manuais.
- **Configurações**:
  - Edição dos dados da oficina (nome, CNPJ, telefone, endereço e responsável técnico).
  - Restauração dos dados de demonstração.

## Estrutura do Projeto

```text
lib/
├── main.dart                              # Ponto de entrada, tema e navegação principal
├── models/
│   └── garage_models.dart                 # Modelos de dados (OS, Cliente, Veículo, Peça, Serviço, etc.)
├── state/
│   └── garage_store.dart                  # Gerenciamento de estado e persistência local
├── utils/
│   └── formatters.dart                    # Formatação de moeda (BRL) e datas (pt-BR)
└── screens/
    ├── dashboard_screen.dart              # Painel inicial e KPIs
    ├── orders_screen.dart                 # Lista e formulário de Ordens de Serviço
    ├── clients_vehicles_screen.dart       # Gestão de Clientes e Veículos
    ├── inventory_services_screen.dart     # Estoque de Peças e Catálogo de Serviços
    ├── schedule_finance_screen.dart       # Agendamentos e Fluxo Financeiro
    └── settings_screen.dart               # Configurações da Oficina
```

## Como Executar e Gerar o APK

### Pré-requisitos
- Flutter SDK instalado (`flutter --version`)
- Android SDK configurado para builds Android

### Comandos
```bash
# Instalar dependências
flutter pub get

# Analisar o código
flutter analyze

# Executar em dispositivo/emulador conectado
flutter run

# Gerar APK de release
flutter build apk --release
```

O APK compilado será gerado em:
`build/app/outputs/flutter-apk/app-release.apk`
