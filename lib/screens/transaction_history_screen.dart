import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../widgets/transaction_card.dart';
import '../widgets/search_bar.dart' as custom_search;
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/responsive.dart';
import '../screens/base_screen.dart';
import 'transaction_detail_screen.dart';

enum DateFilter { all, today, thisWeek, thisMonth }

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  DateFilter _selectedDateFilter = DateFilter.all;
  String _selectedPaymentMethod = 'All';
  String _selectedStatus = 'All';
  List<Transaction> _filteredTransactions = [];

  @override
  void initState() {
    super.initState();
    _updateFilteredTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _updateFilteredTransactions() {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    List<Transaction> transactions = transactionProvider.transactions;

    // Apply date filter
    switch (_selectedDateFilter) {
      case DateFilter.today:
        transactions = transactionProvider.getTodayTransactions();
        break;
      case DateFilter.thisWeek:
        transactions = transactionProvider.getThisWeekTransactions();
        break;
      case DateFilter.thisMonth:
        transactions = transactionProvider.getThisMonthTransactions();
        break;
      case DateFilter.all:
        // No filter
        break;
    }

    // Apply payment method filter
    if (_selectedPaymentMethod != 'All') {
      transactions = transactions.where((t) => t.paymentMethod == _selectedPaymentMethod).toList();
    }

    // Apply status filter
    if (_selectedStatus != 'All') {
      transactions = transactions.where((t) => t.status == _selectedStatus).toList();
    }

    // Apply search filter
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      transactions = transactions.where((t) =>
          t.id.toLowerCase().contains(query.toLowerCase()) ||
          t.customerName.toLowerCase().contains(query.toLowerCase())).toList();
    }

    setState(() {
      _filteredTransactions = transactions;
    });
  }

  Future<void> _onRefresh() async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));
    _updateFilteredTransactions();
  }

  void _onTransactionTap(Transaction transaction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transaction: transaction),
      ),
    );
  }

  Widget _buildDateFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: DateFilter.values.map((filter) {
          String label;
          switch (filter) {
            case DateFilter.all:
              label = 'All';
              break;
            case DateFilter.today:
              label = 'Today';
              break;
            case DateFilter.thisWeek:
              label = 'This Week';
              break;
            case DateFilter.thisMonth:
              label = 'This Month';
              break;
          }

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(label),
              selected: _selectedDateFilter == filter,
              onSelected: (selected) {
                setState(() {
                  _selectedDateFilter = filter;
                });
                _updateFilteredTransactions();
              },
              backgroundColor: Theme.of(context).chipTheme.backgroundColor,
              selectedColor: AppColors.primary.withOpacity(0.2),
              checkmarkColor: AppColors.primary,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPaymentMethodFilter() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<String>(
          value: _selectedPaymentMethod,
          decoration: InputDecoration(
            labelText: 'Payment Method',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: provider.paymentMethods.map((method) {
            return DropdownMenuItem(
              value: method,
              child: Text(method == 'All' ? 'All Methods' : method.toUpperCase()),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedPaymentMethod = value;
              });
              _updateFilteredTransactions();
            }
          },
        );
      },
    );
  }

  Widget _buildStatusFilter() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        return DropdownButtonFormField<String>(
          value: _selectedStatus,
          decoration: InputDecoration(
            labelText: 'Status',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: provider.statuses.map((status) {
            return DropdownMenuItem(
              value: status,
              child: Text(status == 'All' ? 'All Statuses' : status.toUpperCase()),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedStatus = value;
              });
              _updateFilteredTransactions();
            }
          },
        );
      },
    );
  }

  Widget _buildTransactionList() {
    if (_filteredTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long,
              size: 64,
              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions found',
              style: AppTextStyles.bodyLarge.copyWith(
                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    return ResponsiveLayout(
      mobile: ListView.builder(
        itemCount: _filteredTransactions.length,
        itemBuilder: (context, index) {
          final transaction = _filteredTransactions[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TransactionCard(
              transactionId: transaction.id,
              customerName: transaction.customerName,
              totalAmount: transaction.totalAmount,
              dateTime: transaction.dateTime,
              status: transaction.status,
              itemCount: transaction.itemCount,
              onTap: () => _onTransactionTap(transaction),
            ),
          );
        },
      ),
      tablet: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
        ),
        itemCount: _filteredTransactions.length,
        itemBuilder: (context, index) {
          final transaction = _filteredTransactions[index];
          return TransactionCard(
            transactionId: transaction.id,
            customerName: transaction.customerName,
            totalAmount: transaction.totalAmount,
            dateTime: transaction.dateTime,
            status: transaction.status,
            itemCount: transaction.itemCount,
            onTap: () => _onTransactionTap(transaction),
          );
        },
      ),
      desktop: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.8,
        ),
        itemCount: _filteredTransactions.length,
        itemBuilder: (context, index) {
          final transaction = _filteredTransactions[index];
          return TransactionCard(
            transactionId: transaction.id,
            customerName: transaction.customerName,
            totalAmount: transaction.totalAmount,
            dateTime: transaction.dateTime,
            status: transaction.status,
            itemCount: transaction.itemCount,
            onTap: () => _onTransactionTap(transaction),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'Transaction History',
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: BaseScreenLayout(
            padding: Responsive.padding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                custom_search.SearchBar(
                  hintText: 'Search by transaction ID or customer name',
                  controller: _searchController,
                  onChanged: (value) => _updateFilteredTransactions(),
                ),
                const SizedBox(height: 16),

                // Date Filter Chips
                Text(
                  'Date Range',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _buildDateFilterChips(),
                const SizedBox(height: 16),

                // Additional Filters
                ResponsiveLayout(
                  mobile: Column(
                    children: [
                      _buildPaymentMethodFilter(),
                      const SizedBox(height: 12),
                      _buildStatusFilter(),
                    ],
                  ),
                  tablet: Row(
                    children: [
                      Expanded(child: _buildPaymentMethodFilter()),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatusFilter()),
                    ],
                  ),
                  desktop: Row(
                    children: [
                      Expanded(child: _buildPaymentMethodFilter()),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatusFilter()),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Results Count
                Text(
                  '${_filteredTransactions.length} transaction${_filteredTransactions.length != 1 ? 's' : ''} found',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 16),

                // Transaction List/Grid
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: _buildTransactionList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}