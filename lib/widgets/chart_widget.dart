import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

class ChartData {
  final String label;
  final double value;
  final Color color;

  const ChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

class ChartWidget extends StatelessWidget {
  final List<ChartData> data;
  final String title;
  final double height;
  final bool showLabels;
  final bool showValues;

  const ChartWidget({
    super.key,
    required this.data,
    this.title = '',
    this.height = 200,
    this.showLabels = true,
    this.showValues = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Container(
        height: height,
        alignment: Alignment.center,
        child: Text(
          'No data available',
          style: AppTextStyles.bodyMedium,
        ),
      );
    }

    final maxValue = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    final chartHeight = height - (title.isNotEmpty ? 40 : 0) - (showLabels ? 40 : 0);

    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: AppTextStyles.heading4,
            ),
            const SizedBox(height: 16),
          ],
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((item) {
                final barHeight = maxValue > 0 ? (item.value / maxValue) * chartHeight : 0;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (showValues)
                          Text(
                            item.value.toStringAsFixed(1),
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          height: barHeight.toDouble(),
                          decoration: BoxDecoration(
                            color: item.color,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        if (showLabels) ...[
                          const SizedBox(height: 8),
                          Text(
                            item.label,
                            style: AppTextStyles.caption,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}