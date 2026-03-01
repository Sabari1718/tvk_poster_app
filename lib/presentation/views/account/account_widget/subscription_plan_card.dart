// widgets/subscription_plan_card.dart
import 'package:flutter/material.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/subscription_model.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';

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

  /// Plan type from API totalDays (supports Tamil மாதம்/ஆண்டு, English month/year, or 30/180/365).
  static int? planDays(SubscriptionPlan plan) {
    final raw = plan.totalDays.trim();
    final lower = raw.toLowerCase();
    final hasMonth = lower.contains('month') || raw.contains('மாத');
    final hasYear = lower.contains('year') || raw.contains('ஆண்டு');
    if (raw.contains('30') || (lower.contains('1') && hasMonth && !lower.contains('6'))) return 30;
    if (raw.contains('180') || (lower.contains('6') && hasMonth)) return 180;
    if (raw.contains('365') || hasYear) return 365;
    return null;
  }

  /// Localized plan name for bottom bar / anywhere.
  static String displayName(BuildContext context, SubscriptionPlan plan) {
    final days = planDays(plan);
    final lang = AppLocalizations.of(context);
    if (days == 30) return lang.plan1Month;
    if (days == 180) return lang.plan6Months;
    if (days == 365) return lang.plan1Year;
    return plan.subcriptionName;
  }

  /// Localized duration for bottom bar / anywhere.
  static String displayDuration(BuildContext context, SubscriptionPlan plan) {
    final days = planDays(plan);
    final lang = AppLocalizations.of(context);
    if (days == 30) return lang.days30;
    if (days == 180) return lang.days180;
    if (days == 365) return lang.days365;
    return plan.totalDays;
  }

  int? _planDays(SubscriptionPlan plan) => SubscriptionPlanCard.planDays(plan);
  String _localizedPlanName(BuildContext context, int? days) {
    final lang = AppLocalizations.of(context);
    if (days == 30) return lang.plan1Month;
    if (days == 180) return lang.plan6Months;
    if (days == 365) return lang.plan1Year;
    return '';
  }
  String _localizedDuration(BuildContext context, int? days) {
    final lang = AppLocalizations.of(context);
    if (days == 30) return lang.days30;
    if (days == 180) return lang.days180;
    if (days == 365) return lang.days365;
    return '';
  }

  /// Map API description (Tamil or English) to localized text so app language is respected.
  static String localizedDescription(BuildContext context, String desc) {
    final t = desc.trim().toLowerCase();
    final lang = AppLocalizations.of(context);
    // Match Tamil or English keywords for each known feature
    if (t.contains('பிரேம்கள்') || (t.contains('frame') && (t.contains('design') || t.contains('5')))) return lang.descFramesCount;
    if (t.contains('முக்கியமான') || t.contains('நிகழ்வு') || (t.contains('important') && t.contains('day')) || t.contains('event')) return lang.descImportantDays;
    if (t.contains('whatsapp') || t.contains('ஸ்டேட்டஸ்')) return lang.descWhatsappStatus;
    if (t.contains('பதிவிறக்க') || t.contains('எண்ணற்ற') || t.contains('download') || t.contains('unlimited')) return lang.descUnlimitedDownloads;
    return desc.trim();
  }

  @override
  Widget build(BuildContext context) {
    final planDays = _planDays(plan);
    final displayName = planDays != null ? _localizedPlanName(context, planDays) : plan.subcriptionName;
    final displayDuration = planDays != null ? _localizedDuration(context, planDays) : plan.totalDays;

    bool isPremium =
        plan.subcriptionName.toLowerCase().contains('standard') ||
            plan.totalDays.contains('365') ||
            planDays == 365;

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
                        displayName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayDuration,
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
                        SubscriptionPlanCard.localizedDescription(context, desc),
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
                child: Text(
                  AppLocalizations.of(context).choosePlan,
                  style: const TextStyle(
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