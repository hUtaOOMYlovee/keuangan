// File: main.dart
// Income & Expense Tracker - Clean Light Theme
// Cara pakai: buat project baru Flutter, ganti lib/main.dart dengan file ini, tambahkan dependency `intl` di pubspec.yaml, lalu `flutter pub get` dan `flutter run`.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const IncomeExpenseApp());
}

class IncomeExpenseApp extends StatelessWidget {
  const IncomeExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pocket — Income & Expense',
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: true,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
      ),
      home: const HomePage(),
    );
  }
}

class Transaction {
  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isIncome,
    required this.category,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final bool isIncome;
  final String category;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Transaction> _transactions = []; // kosong — user input manual

  double get totalIncome =>
      _transactions.where((t) => t.isIncome).fold(0.0, (p, t) => p + t.amount);

  double get totalExpense =>
      _transactions.where((t) => !t.isIncome).fold(0.0, (p, t) => p + t.amount);

  double get balance => totalIncome - totalExpense;

  final currency = NumberFormat.simpleCurrency(locale: 'id_ID', name: 'Rp');

  void _addTransaction(Transaction tx) {
    setState(() => _transactions.insert(0, tx));
  }

  void _removeTransaction(String id) {
    setState(() => _transactions.removeWhere((t) => t.id == id));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
  }

  Future<void> _openAddSheet() async {
    final result = await showModalBottomSheet<Transaction?>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: AddTransactionSheet(onAdd: _addTransaction),
      ),
    );

    if (result != null) {
      // already added via callback
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi tersimpan')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pocket'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert_rounded)),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBalanceCard(theme),
              const SizedBox(height: 16),
              Expanded(child: _buildTransactionArea()),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildBalanceCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.indigo.shade600, Colors.indigo.shade400]),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text(currency.format(balance), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(children: [
                  _miniStat('Pemasukan', totalIncome, positive: true),
                  const SizedBox(width: 16),
                  _miniStat('Pengeluaran', totalExpense, positive: false),
                ]),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white24,
            child: const Icon(Icons.pie_chart_outline, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, double value, {required bool positive}) {
    final compact = NumberFormat.compactSimpleCurrency(locale: 'id_ID', name: 'Rp');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 6),
        Row(children: [
          Icon(positive ? Icons.arrow_upward : Icons.arrow_downward, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Text(compact.format(value), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ])
      ],
    );
  }

  Widget _buildTransactionArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Transaksi Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Expanded(
            child: _transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined, size: 56, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text('Belum ada transaksi. Gunakan tombol "+" untuk menambah', style: TextStyle(color: Colors.grey.shade600), textAlign: TextAlign.center),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _transactions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final tx = _transactions[i];
                      return Dismissible(
                        key: ValueKey(tx.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _removeTransaction(tx.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 18),
                          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.delete, color: Colors.red),
                        ),
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: tx.isIncome ? Colors.green.shade50 : Colors.red.shade50,
                              child: Icon(tx.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                  color: tx.isIncome ? Colors.green : Colors.red),
                            ),
                            title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${tx.category} • ${DateFormat.yMMMd().format(tx.date)}'),
                            trailing: Text(currency.format(tx.amount), style: TextStyle(color: tx.isIncome ? Colors.green.shade700 : Colors.red.shade700, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key, required this.onAdd});

  final void Function(Transaction tx) onAdd;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtr = TextEditingController();
  final _amountCtr = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isIncome = false;
  String _category = 'Lainnya';

  final List<String> _categories = ['Makanan', 'Transport', 'Belanja', 'Hiburan', 'Pendapatan', 'Lainnya'];

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final tx = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtr.text.trim(),
      amount: double.parse(_amountCtr.text),
      date: _selectedDate,
      isIncome: _isIncome,
      category: _category,
    );

    widget.onAdd(tx);
    Navigator.of(context).pop(tx);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(8))),
          ),
          const SizedBox(height: 12),
          const Text('Tambah Transaksi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _titleCtr,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Masukkan judul' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountCtr,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Jumlah (contoh: 50000)'),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Masukkan jumlah';
                    final parsed = double.tryParse(v);
                    if (parsed == null || parsed <= 0) return 'Jumlah tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Tanggal'),
                          child: Text(DateFormat.yMMMd().format(_selectedDate)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ToggleButtons(
                      isSelected: [_isIncome, !_isIncome],
                      onPressed: (idx) => setState(() => _isIncome = idx == 0),
                      borderRadius: BorderRadius.circular(8),
                      children: const [
                        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Income')),
                        Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Expense')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _category,
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _category = v ?? _category),
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Simpan')),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
              ],
            ),
          )
        ],
      ),
    );
  }
}
