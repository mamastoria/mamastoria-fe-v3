import 'package:flutter/material.dart';
import 'package:mama_story_flutter/core/constants/colors.dart';
import 'package:intl/intl.dart';

class PricingCard extends StatelessWidget {
  const PricingCard({
    super.key,
    required this.name,
    required this.tokens,
    required this.price,
    required this.description,
    this.isHighlighted = false,
  });

  final String name;
  final int tokens;
  final int price;
  final String description;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.primary5 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlighted ? AppColors.primary : AppColors.neutral10,
          width: isHighlighted ? 2 : 1,
        ),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Highlight badge
          if (isHighlighted)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: Colors.amber.shade700, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'PALING LARIS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ],
              ),
            ),
          if (isHighlighted) const SizedBox(height: 12),
          // Package name
          Text(
            name,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isHighlighted ? AppColors.primary : AppColors.foreground,
            ),
          ),
          const SizedBox(height: 4),
          // Tokens
          Text(
            '$tokens Token',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 8),
          // Price
          Text(
            formatter.format(price),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isHighlighted ? AppColors.primary : AppColors.foreground,
            ),
          ),
          const SizedBox(height: 8),
          // Description
          Text(description, style: TextStyle(fontSize: 12, color: AppColors.neutral50)),
        ],
      ),
    );
  }
}
