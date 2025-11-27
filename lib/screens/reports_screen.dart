import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../widgets/chart_widget.dart';
import '../utils/app_text_styles.dart';
import '../utils/app_colors.dart';
import '../utils/responsive.dart';
import '../screens/base_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'This Month';
  String _selectedReportType = 'Sales';

  final List<String> _periods = ['Today', 'This Week', 'This Month', 'This Year'];
  final List<String> _reportTypes = ['Sales', 'Products', 'Categories'];

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'Reports & Analytics',
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: BaseScreenLayout(
            padding: Responsive.padding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filters
                _buildFilters(),

                const SizedBox(height: 24),

                // Summary Cards
                _buildSummaryCards(),

                const SizedBox(height: 24),

                // Main Chart
                _buildMainChart(),

                const SizedBox(height: 24),

                // Additional Charts/Reports
                _buildAdditionalReports(),

                const SizedBox(height: 80), // Bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Filters',
              style: AppTextStyles.heading4,
            ),
            const SizedBox(height: 16),
            ResponsiveLayout(
              mobile: Column(
                children: [
                  _buildPeriodDropdown(),
                  const SizedBox(height: 12),
                  _buildReportTypeDropdown(),
                ],
              ),
              tablet: Row(
                children: [
                  Expanded(child: _buildPeriodDropdown()),
                  const SizedBox(width: 12),
                  Expanded(child: _buildReportTypeDropdown()),
                ],
              ),
              desktop: Row(
                children: [
                  Expanded(child: _buildPeriodDropdown()),
                  const SizedBox(width: 12),
                  Expanded(child: _buildReportTypeDropdown()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedPeriod,
      decoration: const InputDecoration(
        labelText: 'Time Period',
        border: OutlineInputBorder(),
      ),
      items: _periods.map((period) {
        return DropdownMenuItem(
          value: period,
          child: Text(period),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedPeriod = value!;
        });
      },
    );
  }

  Widget _buildReportTypeDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedReportType,
      decoration: const InputDecoration(
        labelText: 'Report Type',
        border: OutlineInputBorder(),
      ),
      items: _reportTypes.map((type) {
        return DropdownMenuItem(
          value: type,
          child: Text(type),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedReportType = value!;
        });
      },
    );
  }

  Widget _buildSummaryCards() {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final transactions = _getFilteredTransactions(provider);
        final totalSales = transactions.fold<double>(0, (sum, t) => sum + t.totalAmount);
        final totalTransactions = transactions.length;
        final averageTransaction = totalTransactions > 0 ? totalSales / totalTransactions : 0;

        return ResponsiveLayout(
          mobile: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildSummaryCard('Total Sales', 'Rp ${totalSales.toStringAsFixed(0)}', Icons.attach_money, AppColors.primary)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryCard('Transactions', totalTransactions.toString(), Icons.receipt, AppColors.secondary)),
                ],
              ),
              const SizedBox(height: 12),
              _buildSummaryCard('Avg Transaction', 'Rp ${averageTransaction.toStringAsFixed(0)}', Icons.trending_up, AppColors.success),
            ],
          ),
          tablet: Row(
            children: [
              Expanded(child: _buildSummaryCard('Total Sales', 'Rp ${totalSales.toStringAsFixed(0)}', Icons.attach_money, AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: _buildSummaryCard('Transactions', totalTransactions.toString(), Icons.receipt, AppColors.secondary)),
              const SizedBox(width: 12),
              Expanded(child: _buildSummaryCard('Avg Transaction', 'Rp ${averageTransaction.toStringAsFixed(0)}', Icons.trending_up, AppColors.success)),
            ],
          ),
          desktop: Row(
            children: [
              Expanded(child: _buildSummaryCard('Total Sales', 'Rp ${totalSales.toStringAsFixed(0)}', Icons.attach_money, AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: _buildSummaryCard('Transactions', totalTransactions.toString(), Icons.receipt, AppColors.secondary)),
              const SizedBox(width: 12),
              Expanded(child: _buildSummaryCard('Avg Transaction', 'Rp ${averageTransaction.toStringAsFixed(0)}', Icons.trending_up, AppColors.success)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.heading4.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainChart() {
    final chartData = _getChartData();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_selectedReportType Trends',
              style: AppTextStyles.heading4,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ChartWidget(
                data: chartData,
                title: _selectedReportType,
                height: 300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalReports() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top Performing Items',
          style: AppTextStyles.heading4,
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: _buildTopItemsList(),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Text(
          'Payment Methods',
          style: AppTextStyles.heading4,
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: _buildPaymentMethodsChart(),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTopItemsList() {
    // Sample data - in real app, this would be calculated from transactions
    final topItems = [
      {'name': 'Coca Cola', 'sales': 450000, 'quantity': 150},
      {'name': 'Lays Potato Chips', 'sales': 375000, 'quantity': 125},
      {'name': 'Bread', 'sales': 240000, 'quantity': 80},
      {'name': 'Milk', 'sales': 180000, 'quantity': 60},
      {'name': 'Soap', 'sales': 120000, 'quantity': 40},
    ];

    return topItems.map((item) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(
                item['name'] as String,
                style: AppTextStyles.bodyMedium,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                'Rp ${(item['sales'] as int).toString()}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                '${item['quantity'] as int}',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildPaymentMethodsChart() {
    // Sample data
    final paymentData = [
      {'method': 'Cash', 'amount': 1200000, 'percentage': 60.0},
      {'method': 'Card', 'amount': 600000, 'percentage': 30.0},
      {'method': 'Digital Wallet', 'amount': 200000, 'percentage': 10.0},
    ];

    return paymentData.map((data) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    data['method'] as String,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Rp ${(data['amount'] as int).toString()}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    '${(data['percentage'] as double).toStringAsFixed(1)}%',
                    style: AppTextStyles.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: (data['percentage'] as double) / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Transaction> _getFilteredTransactions(TransactionProvider provider) {
    // In real app, filter based on _selectedPeriod
    return provider.transactions;
  }

  List<ChartData> _getChartData() {
    // Sample data based on selected report type and period
    switch (_selectedReportType) {
      case 'Sales':
        return [
          ChartData(label: 'Mon', value: 120000, color: AppColors.primary),
          ChartData(label: 'Tue', value: 150000, color: AppColors.primary),
          ChartData(label: 'Wed', value: 180000, color: AppColors.primary),
          ChartData(label: 'Thu', value: 140000, color: AppColors.primary),
          ChartData(label: 'Fri', value: 200000, color: AppColors.primary),
          ChartData(label: 'Sat', value: 250000, color: AppColors.primary),
          ChartData(label: 'Sun', value: 220000, color: AppColors.primary),
        ];
      case 'Products':
        return [
          ChartData(label: 'Coke', value: 150, color: AppColors.primary),
          ChartData(label: 'Chips', value: 125, color: AppColors.secondary),
          ChartData(label: 'Bread', value: 80, color: AppColors.success),
          ChartData(label: 'Milk', value: 60, color: AppColors.warning),
          ChartData(label: 'Soap', value: 40, color: AppColors.error),
        ];
      case 'Categories':
        return [
          ChartData(label: 'Food', value: 400000, color: AppColors.primary),
          ChartData(label: 'Beverages', value: 350000, color: AppColors.secondary),
          ChartData(label: 'Snacks', value: 250000, color: AppColors.success),
          ChartData(label: 'Household', value: 150000, color: AppColors.warning),
          ChartData(label: 'Personal', value: 100000, color: AppColors.error),
        ];
      default:
        return [];
    }
  }
}