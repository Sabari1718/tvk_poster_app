import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/data/models/register_model.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/basic_details_bloc/basic_details_bloc.dart';
import 'package:tvk_poster/presentation/blocs/my_account_bloc/my_account_bloc.dart';
import 'package:tvk_poster/presentation/blocs/registration_bloc/registration_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/common_text_feild.dart';
import 'package:tvk_poster/presentation/cubit/register_form_cubit.dart';
import 'package:tvk_poster/presentation/views/auth/auth_widgets/searchable_drop_down.dart';
import 'package:tvk_poster/presentation/views/auth/login_screen.dart';
import 'package:tvk_poster/presentation/views/btm_nav_bar.dart';
import 'package:tvk_poster/presentation/common_widgets/red_yellow_text.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterFormCubit(),
      child: const _RegisterScreenBody(),
    );
  }
}

class _RegisterScreenBody extends StatefulWidget {
  const _RegisterScreenBody({super.key});

  @override
  State<_RegisterScreenBody> createState() => _RegisterScreenBodyState();
}

class _RegisterScreenBodyState extends State<_RegisterScreenBody> {
  final _formKey = GlobalKey<FormState>();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  void _handleSignUp(BuildContext ctx, RegisterFormState form) {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (form.categoryId == null) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final platform = Platform.isIOS ? "ios" : "android";

    final model = RegistrationModel(
      p1FullName: form.name,
      p1CountryCode: "+91",
      p1Mobile: form.phone,
      p1Email: form.email,
      p1Password: form.password,
      p1RegisterdAt: platform,
      p1CategoryId: form.categoryId!,
      deviceId: '',
    );

    ctx.read<RegistrationBloc>().add(
      SubmitRegistrationEvent(model: model),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: MultiBlocListener(
        listeners: [
          BlocListener<RegistrationBloc, RegistrationState>(
            listener: (context, state) {
              if (state is RegistrationSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.response)),
                );

                if (Platform.isIOS) {
                  secureStorage.delete(key: 'static_auth_token');
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                        builder: (context) => const BtmNavBar()),
                        (route) => false,
                  );
                } else {
                  context.read<MyAccountBloc>().add(
                    PerformMyAccountEvent(isFrameGenerate: true),
                  );
                }
              } else if (state is RegistrationFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error)),
                );
              }
            },
          ),
          BlocListener<MyAccountBloc, MyAccountState>(
            listener: (context, state) {
              if (state is MyAccountSuccess) {
                secureStorage.delete(key: 'static_auth_token');

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                      builder: (context) => const BtmNavBar()),
                      (route) => false,
                );
              } else if (state is MyAccountFailure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Failed to load your account data...'),
                  ),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<BasicDetailsBloc, BasicDetailsState>(
          builder: (context, state) {
            if (state is BasicDetailsLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is BasicDetailsSuccess) {
              final politics =
                  state.appBasicDetails.response.mlaList;

              return BlocBuilder<RegistrationBloc, RegistrationState>(
                builder: (context, regState) {
                  if (regState is RegistrationLoading) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  return SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          physics:
                          const ClampingScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                                minHeight:
                                constraints.maxHeight),
                            child: IntrinsicHeight(
                              child: Padding(
                                padding:
                                const EdgeInsets.all(24),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .stretch,
                                    children: [

                                      const SizedBox(height: 20),

                                      Center(
                                        child: Image.asset(
                                          'assets/images/tvk_logo.png',
                                          height: 120,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      RedYellowText(
                                        text: AppLocalizations.of(context).createAccount,
                                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        'Sign up to get started',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color:
                                          Colors.grey[600],
                                        ),
                                      ),

                                      const SizedBox(height: 32),

                                      BlocBuilder<
                                          RegisterFormCubit,
                                          RegisterFormState>(
                                        builder:
                                            (ctx, form) =>
                                            Column(
                                              children: [

                                                CustomTextField(
                                                  controller:
                                                  TextEditingController(
                                                      text:
                                                      form.name)
                                                    ..selection =
                                                    TextSelection.fromPosition(
                                                      TextPosition(
                                                          offset: form
                                                              .name
                                                              .length),
                                                    ),
                                                  labelText:
                                                  AppLocalizations.of(
                                                      context)
                                                      .fullName,
                                                  keyboardType:
                                                  TextInputType
                                                      .name,
                                                  onChanged: ctx
                                                      .read<
                                                      RegisterFormCubit>()
                                                      .updateName,
                                                  validator:
                                                      (v) =>
                                                  v?.isEmpty ??
                                                      true
                                                      ? "* Full name is required"
                                                      : null,
                                                ),

                                                const SizedBox(
                                                    height: 16),

                                                CustomTextField(
                                                  controller:
                                                  TextEditingController(
                                                      text:
                                                      form.phone)
                                                    ..selection =
                                                    TextSelection.fromPosition(
                                                      TextPosition(
                                                          offset: form
                                                              .phone
                                                              .length),
                                                    ),
                                                  labelText:
                                                  AppLocalizations.of(
                                                      context)
                                                      .phoneNumber,
                                                  keyboardType:
                                                  TextInputType
                                                      .phone,
                                                  onChanged: ctx
                                                      .read<
                                                      RegisterFormCubit>()
                                                      .updatePhone,
                                                  validator:
                                                      (v) {
                                                    if (v
                                                        ?.isEmpty ??
                                                        true) {
                                                      return "* Phone number is required";
                                                    }
                                                    if ((v?.length ??
                                                        0) <
                                                        10) {
                                                      return "* Enter a valid phone number";
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ],
                                            ),
                                      ),

                                      const SizedBox(height: 24),

                                      ElevatedButton(
                                        onPressed: () =>
                                            _handleSignUp(
                                                context,
                                                context
                                                    .read<
                                                    RegisterFormCubit>()
                                                    .state),
                                        style: ElevatedButton
                                            .styleFrom(
                                          backgroundColor:
                                          AppColorConstants
                                              .primaryColor,
                                          padding:
                                          const EdgeInsets
                                              .symmetric(
                                              vertical:
                                              16),
                                          shape:
                                          RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius
                                                .circular(
                                                12),
                                          ),
                                        ),
                                        child: Text(
                                          AppLocalizations.of(
                                              context)
                                              .createAccount,
                                          style:
                                          const TextStyle(
                                            fontSize: 16,
                                            fontWeight:
                                            FontWeight
                                                .bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),

                                      const Spacer(),

                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,
                                        children: [
                                          Text(
                                            AppLocalizations.of(
                                                context)
                                                .alreadyHaveAccount,
                                            style: TextStyle(
                                                color: Colors
                                                    .grey[600]),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(
                                                    context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                    const LoginScreen(),
                                                  ),
                                                ),
                                            child: RedYellowText(
                                              text: AppLocalizations.of(context).signIn,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}