import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:tvk_poster/core/constants/app_color_constants.dart';
import 'package:tvk_poster/presentation/blocs/delete_account_bloc/delete_account_bloc.dart';
import 'package:tvk_poster/presentation/common_widgets/common_button.dart';
import 'package:tvk_poster/presentation/views/account/account_widget/delete_account_warning_card.dart';
import 'package:tvk_poster/presentation/views/auth/register_screen.dart';

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final TextEditingController _reasonController = TextEditingController();
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  void _showDeleteConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Account?'),
          content: const Text(
            'Are you sure you want to delete your account? This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                context.read<DeleteAccountBloc>().add(
                  ClickDeleteAccountBloc(reason: _reasonController.text),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final screenHeight = media.size.height;
    final isTablet = screenWidth > 600;
    return BlocListener<DeleteAccountBloc, DeleteAccountState>(
      listener: (context, state) async {
        if (state is DeleteAccountLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) =>
                const Center(child: CircularProgressIndicator()),
          );
        } else if (state is DeleteAccountSuccess) {
          Navigator.of(context).pop(); // Dismiss loading
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          await secureStorage.deleteAll();

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const RegisterScreen()),
            (route) => false,
          );
        } else if (state is DeleteAccountFailure) {
          Navigator.of(context).pop(); // Dismiss loading
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.error)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Delete Account',
            style: TextStyle(color: Colors.black, fontFamily: 'Poppins-Bold'),
          ),
          backgroundColor: Colors.white,
          scrolledUnderElevation: 0.0,
        ),
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: isTablet ? 32 : 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeleteAccountWarningCard(),
              const SizedBox(height: 14),
              DeleteAccountReasonBox(controller: _reasonController),
              const SizedBox(height: 30),
              CommonButton(
                title: 'Delete Account',
                onTap: () => _showDeleteConfirmationDialog(context),
                bgColor: AppColorConstants.primaryColor,
              ),
              const SizedBox(height: 20),
              Text(
                'This action cannot be undone. Make sure you have backed up any important data.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
