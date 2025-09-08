// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uangly/models/transaction.dart';
import 'package:uangly/widget/balance.card.dart';
import 'package:uangly/widget/stat_card.dart';
import 'package:uangly/widget/transaction_tile.dart';

class DashboardView extends StatelessWidget {
  final String selectedMode; // 'Tanggal' | 'Bulan' | 'Tahun'
  final DateTime selectedDate;
  final List<UanglyNew> transactions;
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final VoidCallback onViewAllPressed;

  const DashboardView({
    super.key,
    required this.selectedMode,
    required this.selectedDate,
    required this.transactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.onViewAllPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                _formatDateTitle(),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
          const SizedBox(height: 20),
          BalanceCard(
            balance: balance,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
          ),
          const SizedBox(height: 20),
          Text('Statistik Cepat',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Transaksi',
                  value: transactions.length.toString(),
                  icon: Icons.receipt,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Kategori',
                  value: _countCategories(transactions).toString(),
                  icon: Icons.category_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Transaksi Terakhir',
                  style: Theme.of(context).textTheme.titleLarge),
              TextButton(
                onPressed: onViewAllPressed,
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...transactions.take(3).map((tx) => Column(
                children: [
                  TransactionTile(transaction: tx),
                  const SizedBox(height: 8),
                ],
              )),
        ],
      ),
    );
  }

  /// Format judul tanggal sesuai mode
  String _formatDateTitle() {
    if (selectedMode == 'Tanggal') {
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(selectedDate);
    } else if (selectedMode == 'Bulan') {
      return DateFormat('MMMM yyyy', 'id_ID').format(selectedDate);
    } else if (selectedMode == 'Tahun') {
      return 'Tahun ${selectedDate.year}';
    }
    return '';
  }

  int _countCategories(List<UanglyNew> transactions) {
    return transactions.map((t) => t.category).toSet().length;
  }
}
