import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SubscriptionPlanCardSkeleton extends StatelessWidget {
  const SubscriptionPlanCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF54B73), Color(0xFFC17BFE)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(21),
        ),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Price Row
              Row(
                children: [
                  _buildBox(height: 20, width: 80),
                  const SizedBox(width: 8),
                  _buildBox(height: 14, width: 40),
                  const Spacer(),
                  const CircleAvatar(radius: 20, backgroundColor: Colors.white),
                ],
              ),
              const SizedBox(height: 16),

              // Title & Description
              _buildBox(height: 14, width: 120),
              const SizedBox(height: 16),
              _buildBox(height: 12, width: double.infinity),
              const SizedBox(height: 12),
              _buildBox(height: 12, width: double.infinity),
              const SizedBox(height: 12),
              _buildBox(height: 12, width: double.infinity * 0.7),
              const SizedBox(height: 20),

              // Features Placeholder
              Text(
                "Kamu Mendapatkan",
                style: theme.textTheme.labelMedium?.copyWith(color: Colors.grey.shade400),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            height: 20,
                            width: 20,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: _buildBox(height: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Spacer(),
              // Button Skeleton
              _buildBox(height: 48, width: double.infinity, radius: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBox({double? height, double? width, double radius = 6}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(radius)),
    );
  }
}
