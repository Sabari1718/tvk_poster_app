// screens/subscription_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/subscription_model.dart';
import 'package:tvk_poster/data/repositories/account_repo.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/subscription_bloc/subscription_bloc.dart';
import 'package:tvk_poster/presentation/views/account/account_widget/subscription_plan_card.dart';
import 'package:tvk_poster/presentation/views/account/payu_webview.dart';
import 'package:tvk_poster/presentation/views/account/payment_success_screen.dart';
import 'package:tvk_poster/presentation/views/account/payment_failure_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    context.read<SubscriptionBloc>().add(PerformSubscriptionEvent());
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> startPayment(SubscriptionPlan plan) async {
    final lang = AppLocalizations.of(context);
    setState(() => _loading = true);

    try {
      final orderData = await AccountRepo().createOrderHtml(
        subscriptionId: plan.subcriptionId.toString(),
        amount: plan.price,
      );

      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PayUWebView(
            htmlData: orderData['html'],
            txnid: orderData['txnid'],
          ),
        ),
      );

      if (result == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentSuccessScreen(
              amount: plan.price,
              transactionId: "Web Transaction",
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const PaymentFailureScreen(
              errorMessage: "Payment failed",
            ),
          ),
        );
      }
    } catch (e) {
      _showSnack(lang.somethingWrong);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    /// ✅ LANGUAGE OBJECT
    final lang = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          lang.subscription,
          style: const TextStyle(
              color: Colors.black,
              fontFamily: 'Poppins-Bold'),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),

      backgroundColor: Colors.white,

      body: BlocBuilder<SubscriptionBloc, SubscriptionState>(
        builder: (context, state) {

          if (state is SubscriptionDataLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SubscriptionDataSuccess) {

            final data = state.subscripData.response;
            final subscriptions = data.subscriptions;

            if (subscriptions.isEmpty) {
              return Center(
                child: Text(lang.noPlans),
              );
            }

            final selectedId =
                state.selectedPlanId ??
                    subscriptions.first.subcriptionId;

            final selectedPlan = subscriptions.firstWhere(
                  (plan) => plan.subcriptionId == selectedId,
              orElse: () => subscriptions.first,
            );

            return Stack(
              children: [

                Column(
                  children: [

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 20),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [

                            Text(
                              lang.subscriptionPlans,
                              style: TextStyle(
                                fontSize: 22,
                                fontFamily: 'Poppins-Bold',
                                color: AppColorConstants.primaryColor,
                              ),
                            ),

                            const SizedBox(height: 8),

                            /// ✅ FIXED TEXT
                            Text(
                              lang.choosePlan,
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600]),
                            ),

                            const SizedBox(height: 24),

                            ...subscriptions.map((plan) {
                              return SubscriptionPlanCard(
                                plan: plan,
                                isSelected:
                                selectedId ==
                                    plan.subcriptionId,
                                onSelect: () {
                                  context
                                      .read<SubscriptionBloc>()
                                      .add(
                                    SelectSubscriptionPlanEvent(
                                        plan.subcriptionId),
                                  );
                                },
                                onChoose: () =>
                                    startPayment(plan),
                              );
                            }),

                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),

                    /// ✅ BOTTOM BAR
                    Container(
                      padding:
                      const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [

                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                SubscriptionPlanCard.displayName(
                                    context, selectedPlan),
                              ),
                              Text(
                                SubscriptionPlanCard.displayDuration(
                                    context, selectedPlan),
                              ),
                            ],
                          ),

                          ElevatedButton(
                            onPressed: _loading
                                ? null
                                : () => startPayment(
                                selectedPlan),
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              AppColorConstants
                                  .primaryColor,
                            ),
                            child: _loading
                                ? const CircularProgressIndicator(
                                color: Colors.white)
                                : Text(
                              lang.subscribe,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (_loading)
                  Container(
                    color: Colors.black12,
                    child: const Center(
                        child:
                        CircularProgressIndicator()),
                  ),
              ],
            );
          }

          if (state is SubscriptionDataFailure) {
            return Center(
                child: Text(lang.failedLoad));
          }

          return Center(
              child: Text(lang.somethingWrong));
        },
      ),
    );
  }
}