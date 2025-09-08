import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uangly/models/transaction.dart'; // class UanglyNew

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Ambil user ID dari Supabase Auth
  String _getUserId() {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw Exception('User belum login.');
    }
    return user.id;
  }

  /// CREATE
  Future<void> insertTransaction(UanglyNew trx) async {
    try {
      final userId = _getUserId();
      final data = trx.toMap(includeId: false)..['user_id'] = userId;


      await _client.from('uanglynew').insert(data);

    } catch (e) {
      throw Exception('Gagal menyimpan transaksi: $e');
    }
  }

  /// READ
  Future<List<UanglyNew>> getTransactions() async {
    try {
      final userId = _getUserId();
      final rows = await _client
          .from('uanglynew')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      return (rows as List<dynamic>)
          .map((e) => UanglyNew.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil transaksi: $e');
    }
  }

  /// UPDATE
  Future<void> updateTransaction(UanglyNew trx) async {
    if (trx.id == null) {
      throw Exception('ID transaksi tidak boleh null untuk update');
    }
    try {
      final userId = _getUserId();
      final data = trx.toMap()
        ..remove('id')
        ..putIfAbsent('user_id', () => userId);

      await _client
          .from('uanglynew')
          .update(data)
          .eq('id', trx.id!)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Gagal mengupdate transaksi: $e');
    }
  }

  /// DELETE
 Future<void> deleteTransaction(int id) async {
    try {
      final userId = _getUserId();


      await _client.from('uanglynew').delete().eq('id', id).eq(
          'user_id', userId); // Sudah cukup, jika gagal akan dilempar exception
    } catch (e) {
      throw Exception('Gagal menghapus transaksi: $e');
    }
  }


}
