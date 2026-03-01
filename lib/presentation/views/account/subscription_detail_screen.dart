import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/payment_info/payment_info_bloc.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PaymentInfoBloc()..add(FetchPaymentInfo()),
      child: SubscriptionDetail(),
    );
  }
}

class SubscriptionDetail extends StatelessWidget {
  const SubscriptionDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          lang.detail,
          style: const TextStyle(color: Colors.black, fontFamily: 'Poppins-Bold'),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: Colors.white,
      body: BlocBuilder<PaymentInfoBloc, PaymentInfoState>(
        builder: (context, state) {
          if (state is PaymentInfoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PaymentInfoError) {
            return Center(child: Text(state.message));
          } else if (state is PaymentInfoLoaded) {
            final details = state.paymentDetails;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(children: [BillInfoCard(details: details)]),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class BillInfoCard extends StatelessWidget {
  final dynamic details; // Using dynamic or specific type if imported
  const BillInfoCard({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final lang = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 245, 248, 250),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueAccent, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.billingInformation,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins-Medium',
            ),
          ),
          const SizedBox(height: 24),
          detailCard(context, Icons.subscriptions, lang.plan, details.planName),
          const SizedBox(height: 14),
          detailCard(context, Icons.payment, lang.amountPaid, '₹${details.amount}'),
          const SizedBox(height: 14),
          detailCard(
            context,
            Icons.date_range,
            lang.nextBillingDate,
            details.nextBillDate,
          ),
          if (details.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              lang.description,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...details.description
                .map<Widget>(
                  (desc) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 16,
                          color: Colors.green,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            desc.trim(),
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ],
        ],
      ),
    );
  }

  Widget detailCard(BuildContext context, IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: AppColorConstants.primaryColor.withOpacity(0.05),
          ),
          child: Icon(icon, color: AppColorConstants.primaryColor),
        ),
        const SizedBox(width: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15)),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
