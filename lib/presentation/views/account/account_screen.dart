import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvk_poster/core/constants/app_icon_data_constants.dart';
import 'package:tvk_poster/core/local_storage/local_storage_service.dart';
import 'package:tvk_poster/core/service/app_version_code.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/my_account_bloc/my_account_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/common_button.dart';
import 'package:tvk_poster/presentation/common_widgets/error_view.dart';
import 'package:tvk_poster/presentation/cubit/bottom_nav_cubit/bottom_nav_cubit.dart';
import 'package:tvk_poster/presentation/views/account/account_widget/account_header.dart';
import 'package:tvk_poster/presentation/views/account/account_widget/account_menu_item.dart';
import 'package:tvk_poster/presentation/views/account/account_widget/account_not_signed_in.dart';
import 'package:tvk_poster/presentation/views/account/webview_screen.dart';
import 'package:tvk_poster/presentation/views/auth/login_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String? paymentStatus;

  @override
  void initState() {
    super.initState();
    context.read<MyAccountBloc>().add(
      PerformMyAccountEvent(isFrameGenerate: false),
    );
    fetchPaymentStatus();
  }

  Future<void> fetchPaymentStatus() async {
    final status = await LocalStorageService().getPaymentStatus();
    setState(() {
      paymentStatus = status ?? '0';
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      if (Platform.isAndroid)
        {
          'icon': AppIconDataConstants.subscription,
          'title': AppLocalizations.of(context).subscription,
          'route':
          paymentStatus != '2'
              ? '/subscription'
              : '/subscriptionDetail',
          'link': null,
        },
      {
        'icon': AppIconDataConstants.frame,
        'title': AppLocalizations.of(context).myFrame,
        'route': '/editFrame',
        'link': null,
      },
      {
        'icon': Icons.contact_page,
        'title': AppLocalizations.of(context).contactUs,
        'route': '/contactUs',
        'link': null,
      },
      {
        'icon': AppIconDataConstants.delete,
        'title': AppLocalizations.of(context).deleteAccount,
        'route': '/deleteAccount',
        'link': null,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).myAccount,
          style: const TextStyle(
            color: Colors.black,
            fontFamily: 'Poppins-Bold',
          ),
        ),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
      ),
      backgroundColor: Colors.white,

      body: BlocListener<MyAccountBloc, MyAccountState>(
        listener: (context, state) {
          if (state is LogoutSuccess) {
            context.read<BottomNavCubit>().changeTab(0);
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
            );
          }
        },

        child: BlocBuilder<MyAccountBloc, MyAccountState>(
          builder: (context, state) {
            if (state is MyAccountLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MyAccountSuccess) {
              return Column(
                children: [

                  /// ✅ HEADER (EDIT CLICK → MY FRAME)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 14),
                    child: AccountHeader(
                      imageUrl: state.accountData.data.photo,
                      userName: state.accountData.data.name,
                      userEmail: state.accountData.data.mobile,

                      /// 🔥 CHANGED HERE
                      onEdit: () {
                        Navigator.pushNamed(context, '/editFrame');
                      },
                    ),
                  ),

                  const Divider(thickness: 0.5),

                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 12),
                      itemCount: menuItems.length,
                      itemBuilder: (context, index) {
                        final item = menuItems[index];

                        return AccountMenuItem(
                          icon: item['icon'],
                          title: item['title'],
                          onTap: () async {
                            final link = item['link'];
                            final route = item['route'];

                            if (link != null &&
                                link.toString().isNotEmpty) {
                              final url = Uri.parse(link);
                              if (await canLaunchUrl(url)) {
                                await launchUrl(
                                  url,
                                  mode: LaunchMode.inAppWebView,
                                );
                              }
                            } else if (route != null) {
                              Navigator.pushNamed(context, route);
                            }
                          },
                        );
                      },
                    ),
                  ),

                  const Divider(thickness: 0.5),

                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      children: [

                        CommonButton(
                          title: AppLocalizations.of(context).logout,
                          bgColor: Colors.black,
                          onTap: () {
                            context
                                .read<MyAccountBloc>()
                                .add(LogoutBlotusressed());
                          },
                        ),

                        const SizedBox(height: 10),

                        FutureBuilder<String>(
                          future: getAppVersion(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const SizedBox();
                            }
                            return Text(
                              'Version: ${snapshot.data}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blueGrey.shade300,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            if (state is MyAccountFailure) {
              return ErrorView(
                message: 'Something went wrong',
                onRetry: () {
                  context.read<MyAccountBloc>().add(
                    PerformMyAccountEvent(isFrameGenerate: false),
                  );
                },
              );
            }

            if (state is MyAccountNoAccess) {
              return AccountNotSignedIn(
                onPress: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LoginScreen()),
                  );
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}