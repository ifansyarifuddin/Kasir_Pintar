import 'package:flutter/material.dart';
import '../utils/app_text_styles.dart';
import '../utils/app_colors.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_action_button.dart';
import '../widgets/chart_widget.dart';
import '../widgets/notification_banner.dart';
import '../utils/responsive.dart';
import 'base_screen.dart';
import 'pos_screen.dart';
import 'transaction_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Sample data - in real app, this would come from providers/models
  final String userName = 'John Doe';
  final List<Map<String, dynamic>> stats = [
    {
      'title': 'Total Sales',
      'value': 'Rp 2,450,000',
      'icon': Icons.attach_money,
      'percentageChange': 12.5,
    },
    {
      'title': 'Today\'s Sales',
      'value': 'Rp 850,000',
      'icon': Icons.today,
      'percentageChange': 8.2,
    },
    {
      'title': 'Pending Orders',
      'value': '12',
      'icon': Icons.pending,
      'percentageChange': -5.1,
    },
  ];

  final List<Map<String, dynamic>> quickActions = [
    {
      'label': 'Start POS',
      'icon': Icons.point_of_sale,
      'action': 'pos',
    },
    {
      'label': 'View History',
      'icon': Icons.history,
      'action': 'history',
    },
    {
      'label': 'Manage Products',
      'icon': Icons.inventory,
      'action': 'products',
    },
    {
      'label': 'View Reports',
      'icon': Icons.bar_chart,
      'action': 'reports',
    },
  ];

  final List<ChartData> chartData = [
    ChartData(label: 'Mon', value: 120000, color: AppColors.primary),
    ChartData(label: 'Tue', value: 150000, color: AppColors.primary),
    ChartData(label: 'Wed', value: 180000, color: AppColors.primary),
    ChartData(label: 'Thu', value: 140000, color: AppColors.primary),
    ChartData(label: 'Fri', value: 200000, color: AppColors.primary),
    ChartData(label: 'Sat', value: 250000, color: AppColors.primary),
    ChartData(label: 'Sun', value: 220000, color: AppColors.primary),
  ];

  bool hasNotifications = true;
  String notificationMessage = 'Low stock alert: Coke and Sprite are running low.';

  Future<void> _onRefresh() async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    // In real app, refresh data from providers
    setState(() {
      // Update data
    });
  }

  void _onQuickAction(String action) {
    if (action == 'pos') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const POSScreen()),
      );
    } else if (action == 'history') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const TransactionHistoryScreen()),
      );
    } else {
      // In real app, navigate to respective screens
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Navigate to $action screen')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: BaseScreenLayout(
              padding: Responsive.padding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Message
                  Text(
                    'Welcome back, $userName!',
                    style: AppTextStyles.heading3.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.displaySmall?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Here\'s your business overview for today.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Stats Cards
                  ResponsiveLayout(
                    mobile: Column(
                      children: stats.map((stat) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: StatCard(
                          title: stat['title'],
                          value: stat['value'],
                          icon: stat['icon'],
                          percentageChange: stat['percentageChange'],
                        ),
                      )).toList(),
                    ),
                    tablet: Row(
                      children: stats.map((stat) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: StatCard(
                            title: stat['title'],
                            value: stat['value'],
                            icon: stat['icon'],
                            percentageChange: stat['percentageChange'],
                          ),
                        ),
                      )).toList(),
                    ),
                    desktop: Row(
                      children: stats.map((stat) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: StatCard(
                            title: stat['title'],
                            value: stat['value'],
                            icon: stat['icon'],
                            percentageChange: stat['percentageChange'],
                          ),
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sales Chart
                  Text(
                    'Weekly Sales Overview',
                    style: AppTextStyles.heading4,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ChartWidget(
                      data: chartData,
                      title: 'Sales (Rp)',
                      height: 250,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Quick Actions
                  Text(
                    'Quick Actions',
                    style: AppTextStyles.heading4,
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: Responsive.gridCrossAxisCount(context),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1,
                    ),
                    itemCount: quickActions.length,
                    itemBuilder: (context, index) {
                      final action = quickActions[index];
                      return QuickActionButton(
                        label: action['label'],
                        icon: action['icon'],
                        onPressed: () => _onQuickAction(action['action']),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Notification Banner
                  if (hasNotifications) ...[
                    NotificationBanner(
                      message: notificationMessage,
                      type: NotificationType.warning,
                      onClose: () {
                        setState(() {
                          hasNotifications = false;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 33),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}