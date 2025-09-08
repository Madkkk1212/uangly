// ignore_for_file: depend_on_referenced_packages

import 'package:intl/intl.dart';

/// Model untuk transaksi keuangan di aplikasi Uangly.
class UanglyNew {
  final int? id;
  final String userId; // ID pengguna dari Supabase Auth
  final String title; // Judul transaksi
  final double amount; // Jumlah uang
  final DateTime date; // Tanggal transaksi
  final bool isIncome; // True = pemasukan, False = pengeluaran
  final String category; // Kategori (default: Lainnya)

  UanglyNew({
    this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.date,
    required this.isIncome,
    this.category = 'Lainnya',
  });

  /// Format jumlah uang ke format IDR (Rp).
  String formattedAmount() {
    final formatCurrency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
    return "${isIncome ? '+' : '-'}${formatCurrency.format(amount)}";
  }

  /// Buat objek dari map hasil query Supabase.
  factory UanglyNew.fromMap(Map<String, dynamic> map) {
    return UanglyNew(
      id: map['id'] as int?,
      userId: map['user_id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date']),
      isIncome: map['is_income'] ?? false,
      category: map['category'] ?? 'Lainnya',
    );
  }

  /// Ubah objek ke map untuk insert/update ke Supabase.
  /// [includeId]: True jika ingin menyertakan ID (default true).
  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = {
      'user_id': userId,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'is_income': isIncome,
      'category': category,
    };

    if (includeId && id != null) {
      map['id'] = id!;
    }

    return map;
  }
}
