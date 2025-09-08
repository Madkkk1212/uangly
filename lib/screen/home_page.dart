// ignore_for_file: depend_on_referenced_packages, deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uangly/models/transaction.dart';
import 'package:uangly/screen/dashboard_view.dart';
import 'package:uangly/utilits/bot_nav_bar.dart';
import 'package:uangly/utilits/supabase.dart';
import 'package:uangly/widget/analytcis_charts.dart';
import 'package:uangly/widget/transaction_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SupabaseService _supabaseService = SupabaseService();
  final PageController _pageController = PageController();

  List<UanglyNew> transactions = [];

  DateTime selectedDate = DateTime.now();
  String selectedMode = 'Tanggal'; // 'Tanggal' | 'Bulan' | 'Tahun'
  int _selectedIndex = 0;
  DateTime? _lastBackPressed; // <-- Tambahan untuk handle back

  @override
  void initState() {
    super.initState();
    _fetchTransactions();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactions() async {
    final data = await _supabaseService.getTransactions();
    setState(() => transactions = data);
  }

  List<UanglyNew> get filteredTransactions {
    return transactions.where((t) {
      if (selectedMode == 'Tanggal') {
        return t.date.year == selectedDate.year &&
            t.date.month == selectedDate.month &&
            t.date.day == selectedDate.day;
      } else if (selectedMode == 'Bulan') {
        return t.date.year == selectedDate.year &&
            t.date.month == selectedDate.month;
      } else if (selectedMode == 'Tahun') {
        return t.date.year == selectedDate.year;
      }
      return true;
    }).toList();
  }

  void _onTabTapped(int index) {
    setState(() => _selectedIndex = index);
    _pageController.jumpToPage(index);
  }

  Future<bool> _handleWillPop() async {
    // Kalau bukan tab pertama, pindah ke Dashboard
    if (_selectedIndex != 0) {
      _onTabTapped(0);
      return false;
    }

    // Sudah di Dashboard -> butuh double back untuk keluar
    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tekan sekali lagi untuk keluar')),
      );
      return false;
    }
    return true;
  }

  Future<void> _logoutWithConfirmation() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await Supabase.instance.client.auth.signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final totalIncome = filteredTransactions
        .where((t) => t.isIncome)
        .fold<double>(0, (sum, t) => sum + t.amount);
    final totalExpense = filteredTransactions
        .where((t) => !t.isIncome)
        .fold<double>(0, (sum, t) => sum + t.amount);
    final balance = totalIncome - totalExpense;

    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BottomNavBar(
            currentIndex: _selectedIndex,
            onTap: _onTabTapped,
          ),
        ),
        appBar: AppBar(
          title: const Text(
            'CatatUang',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              letterSpacing: 1.2,
              shadows: [
                Shadow(
                  blurRadius: 2.0,
                  color: Colors.black12,
                  offset: Offset(1.0, 1.0),
                )
              ],
            ),
          ),
          centerTitle: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade900, Colors.indigo.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  spreadRadius: 1,
                )
              ],
            ),
          ), 
 
         
          elevation: 5,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
          actions: [
             IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Keluar',
              onPressed: _logoutWithConfirmation,
            ),
            _buildDateFilterDropdown(),
            if (selectedMode == 'Bulan')
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.date_range, size: 24),
                ),
                onPressed: _openMonthPicker,
                tooltip: 'Pilih Bulan',
              ),
            if (selectedMode == 'Tanggal')
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.calendar_month, size: 24),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: Colors.blue.shade900,
                            onPrimary: Colors.white,
                            onSurface: Colors.grey[800]!,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blue.shade900,
                            ),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
              ),
            if (selectedMode == 'Tahun')
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.event, size: 24),
                ),
                onPressed: _openYearPicker,
                tooltip: 'Pilih Tahun',
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: Stack(
          children: [
           Positioned.fill(
              child: Container(
                color: const Color(
                    0xFF1E1E2D), // gelap modern, cocok untuk dark theme
              ),
            ),

            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade100.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                DashboardView(
                  selectedMode: selectedMode,
                  selectedDate: selectedDate,
                  transactions: filteredTransactions,
                  totalIncome: totalIncome,
                  totalExpense: totalExpense,
                  balance: balance,
                  onViewAllPressed: () => _onTabTapped(1),
                ),
                TransactionList(
                  selectedDate: selectedDate,
                  selectedMode: selectedMode,
                  transactions: filteredTransactions,
                  onAddTransaction: (newTransaction) async {
                    await _supabaseService.insertTransaction(newTransaction);
                    setState(() {
                      selectedDate = newTransaction
                          .date; // PENTING: set tanggal ke tanggal transaksi baru
                    });
                    _fetchTransactions();
                  },

                onDeleteTransaction: (trx) async {
  if (trx.id != null) {
    await _supabaseService.deleteTransaction(trx.id!);
    _fetchTransactions(); // refresh local list
  }
},



                  onDateChanged: (d) => setState(() => selectedDate = d),
                ),
                AnalyticsCharts(
                  transactions: transactions,
                  totalIncome: totalIncome,
                  totalExpense: totalExpense,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuButton<String> _buildDateFilterDropdown() {
    return PopupMenuButton<String>(
      icon: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.filter_alt, size: 24),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 5,
      onSelected: (val) {
        setState(() {
          selectedMode = val;
          if (val == 'Bulan') {
            _openMonthPicker();
          } else if (val == 'Tahun') {
            _openYearPicker();
          }
        });
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'Tanggal',
          child: Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.blue.shade900),
              const SizedBox(width: 10),
              const Text('Filter Tanggal',
                  style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'Bulan',
          child: Row(
            children: [
              Icon(Icons.date_range, color: Colors.blue.shade900),
              const SizedBox(width: 10),
              const Text('Filter Bulan',
                  style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'Tahun',
          child: Row(
            children: [
              Icon(Icons.event, color: Colors.blue.shade900),
              const SizedBox(width: 10),
              const Text('Filter Tahun',
                  style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openMonthPicker() async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        int tempYear = selectedDate.year;
        int tempMonth = selectedDate.month;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_left),
                    onPressed: () => setStateDialog(() => tempYear--),
                  ),
                  Text(
                    tempYear.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_right),
                    onPressed: () => setStateDialog(() => tempYear++),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: 12,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.3,
                  ),
                  itemBuilder: (context, index) {
                    final month = index + 1;
                    final isSelected = month == tempMonth;
                    return GestureDetector(
                      onTap: () {
                        setStateDialog(() => tempMonth = month);
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.blue.shade700
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          DateFormat('MMMM', 'id_ID')
                              .format(DateTime(0, month)),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, DateTime(tempYear, tempMonth, 1));
                  },
                  child: const Text('Pilih'),
                ),
              ],
            );
          },
        );
      },
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _openYearPicker() async {
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        int tempYear = selectedDate.year;

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text(
                'Pilih Tahun',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: 20,
                  itemBuilder: (context, index) {
                    final year = 2020 + index;
                    return ListTile(
                      title: Text(year.toString()),
                      trailing: year == tempYear
                          ? const Icon(Icons.check, color: Colors.blue)
                          : null,
                      onTap: () {
                        setStateDialog(() => tempYear = year);
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, DateTime(tempYear, 1, 1));
                  },
                  child: const Text('Pilih'),
                ),
              ],
            );
          },
        );
      },
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }
}
