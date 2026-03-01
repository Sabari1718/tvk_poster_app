// widgets/subscription_plan_card.dart
import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/subscription_model.dart';

class SubscriptionPlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onChoose;

  const SubscriptionPlanCard({
    super.key,
    required this.plan,
    required this.isSelected,
    required this.onSelect,
    required this.onChoose,
  });

  // ✅ Convert Month / Year properly to Days
  String _formatDays(String value) {
    final lower = value.toLowerCase().trim();

    if (lower.contains("1") && lower.contains("month")) {
      return "30 Days";
    } else if (lower.contains("6") && lower.contains("month")) {
      return "180 Days";
    } else if (lower.contains("1") && lower.contains("year")) {
      return "365 Days";
    }

    // If backend already sends 30 / 180 / 365
    if (lower == "30") return "30 Days";
    if (lower == "180") return "180 Days";
    if (lower == "365") return "365 Days";

    return value;
  }

  @override
  Widget build(BuildContext context) {
    bool isPremium =
        plan.subcriptionName.toLowerCase().contains('standard') ||
            plan.totalDays.contains('365');

    final double increasedPrice = double.parse(plan.price) * 1.3;

    return GestureDetector(
      onTap: onSelect,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: isSelected
              ? LinearGradient(
            colors: isPremium
                ? [const Color(0xFF6A11CB), const Color(0xFF2575FC)]
                : [
              AppColorConstants.primaryColor,
              AppColorConstants.primaryColor.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : null,
          color: isSelected ? null : Colors.white,
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColorConstants.blackColorText.withOpacity(0.1),
            width: 2,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color:
              (isPremium
                  ? const Color(0xFF2575FC)
                  : AppColorConstants.primaryColor)
                  .withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.subcriptionName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // ✅ Correct Days Display Here
                      Text(
                        _formatDays(plan.totalDays),
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? Colors.white.withOpacity(0.8)
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withOpacity(0.2)
                        : AppColorConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '₹${plan.price}',
                        style: TextStyle(
                          fontSize: 22,
                          fontFamily: 'Poppins-Bold',
                          color: isSelected
                              ? Colors.white
                              : AppColorConstants.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '₹${increasedPrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? Colors.white70
                              : AppColorConstants.primaryColor,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(
              color: isSelected
                  ? Colors.white.withOpacity(0.2)
                  : Colors.grey[200],
            ),
            const SizedBox(height: 16),
            ...plan.description.map(
                  (desc) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: isSelected
                          ? Colors.white
                          : AppColorConstants.primaryColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        desc.trim(),
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? Colors.white.withOpacity(0.9)
                              : Colors.black38,
                          fontFamily: 'Poppins-Medium',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (isSelected) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onChoose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: isPremium
                      ? const Color(0xFF6A11CB)
                      : AppColorConstants.primaryColor,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Choose Plan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}