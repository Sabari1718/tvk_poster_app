import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/l10n/app_localizations.dart';
import 'package:tvk_poster/presentation/blocs/login_bloc/login_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/common_text_feild.dart';
import 'package:tvk_poster/presentation/views/account/webview_screen.dart';
import 'package:tvk_poster/presentation/views/auth/register_screen.dart';
import 'package:tvk_poster/presentation/views/auth/forget_password_screen.dart';
import 'package:tvk_poster/presentation/views/btm_nav_bar.dart';
import 'package:tvk_poster/presentation/common_widgets/red_yellow_text.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _numberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  @override
  void dispose() {
    _numberController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 600;

    return Scaffold(
      // resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            // Listen for Login Failure
            BlocListener<LoginBloc, LoginState>(
              listener: (context, state) {
                if (state is LoginFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.error)));
                }
              },
            ),
            // Trigger MyAccount fetch on Login Success
            BlocListener<LoginBloc, LoginState>(
              listener: (context, state) {
                if (state is LoginSuccess) {
                  secureStorage.delete(key: 'static_auth_token');
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const BtmNavBar()),
                    (route) => false,
                  );
                }
              },
            ),

            // Navigate on MyAccount Success, show error on failure
          ],
          child: BlocBuilder<LoginBloc, LoginState>(
            builder: (context, loginState) {
              // Show full-screen loader during login
              if (loginState is LoginLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              // Default: Show Login Form
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isLargeScreen ? screenWidth * 0.2 : 24.0,
                    vertical: 16.0,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ... [Your existing form widgets remain unchanged]
                        Image.asset(
                          'assets/images/tvk_logo.png',
                          height: 150,
                          width: 150,
                        ),

                        RedYellowText(
                          text: AppLocalizations.of(context).login,
                          style: TextStyle(
                            fontSize: isLargeScreen ? 36 : 28,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: isLargeScreen ? 48 : 32),

                        CustomTextField(
                          controller: _numberController,
                          labelText: AppLocalizations.of(context).enterNumber,

                          keyboardType: TextInputType.number,
                          maxLength: 10,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return " * Number is Required";
                            }
                            if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                              return " * Enter a valid 10-digit number";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          controller: _passwordController,
                          labelText: AppLocalizations.of(context).enterPassword,
                          isPassword: true,
                          obscureText:
                              true, // Fixed: was using immutable _obscurePassword
                        ),

                        Align(
                          alignment: Alignment.bottomRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ForgetPasswordScreen(),
                                ),
                              );
                            },
                            child: Text(
                              AppLocalizations.of(context).forgetPassword,
                              style: TextStyle(
                                fontFamily: 'Poppins-Medium',
                                fontSize: screenWidth * 0.035,
                                color: AppColorConstants.primaryColor,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),

                        ElevatedButton(
                          onPressed: loginState is LoginLoading
                              ? null
                              : () {
                                  FocusScope.of(context).unfocus();

                                  if (_formKey.currentState!.validate()) {
                                    context.read<LoginBloc>().add(
                                      LoginBlotusressed(
                                        number: _numberController.text.trim(),
                                        password: _passwordController.text,
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            backgroundColor: AppColorConstants.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                          child: loginState is LoginLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  AppLocalizations.of(context).login,
                                  style: TextStyle(fontSize: 18),
                                ),
                        ),

                        SizedBox(height: screenWidth * 0.099),

                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              AppLocalizations.of(context).dontHaveAccount,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: RedYellowText(
                                text: AppLocalizations.of(context).createAccount,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WebViewScreen(
                                  title: 'Privacy Policy',
                                  url: 'https://lotusposter.in/privacy-policy',
                                ),
                              ),
                            );
                          },
                          child: const Text('Privacy Policy'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
