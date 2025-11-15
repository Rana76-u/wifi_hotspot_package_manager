import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/offline_storage.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Login%20Screen/data/login_datasource.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_bottom_nav.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_button.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_textfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isLoading = false;

  void _handleLogin() async {
    setState(() {
      isLoading = true;
    });
    // Check if phone number is empty or not
    if (phoneController.text.isEmpty || phoneController.text == '') {
      // Show Failed Message
      CustomSnackBar.show(
        context: context,
        message: 'Phone Number can not be empty',
        type: SnackBarType.failure,
        duration: const Duration(seconds: 3),
      );
    }
    // Check if password is empty or not
    else if (passwordController.text.isEmpty) {
      CustomSnackBar.show(
        context: context,
        message: 'Password can not be empty',
        type: SnackBarType.failure,
        duration: const Duration(seconds: 3),
      );
    }
    // if phone & pass is filled then
    else {
      final result = await LoginDatasource().login(
        phoneController.text,
        passwordController.text,
      );

      if (result == 'Something went wrong. Please Try Again' && mounted) {
        CustomSnackBar.show(
          context: context,
          message: 'Something went wrong. Please Try Again',
          type: SnackBarType.failure,
          duration: const Duration(seconds: 3),
        );
      } else {
        // if success then show snackbar & save info.
        if (result[0]['message'] == 'success' && mounted) {
          CustomSnackBar.show(
            context: context,
            message: 'Login Successful',
            type: SnackBarType.success,
            duration: const Duration(seconds: 3),
          );

          await OfflineStorage().storeUserInfo(
            result[0]['id'],
            result[0]['name'],
            result[0]['role'],
            phoneController.text,
            passwordController.text,
          );

          if (mounted) {
            context.read<PackageGeneratorBloc>().add(LoadPackageStatsEvent());
            CustomRouter().goto(
              context,
              const CustomBottomNav(initialIndex: 0),
            );
          }
        }
        // if failed then show snackbar
        else if (result[0]['message'] == 'failed' && mounted) {
          CustomSnackBar.show(
            context: context,
            message: 'Phone Number/Password Is Incorrect',
            type: SnackBarType.failure,
            duration: const Duration(seconds: 3),
          );
        }
        // if other error then show error
        else {
          if (mounted) {
            CustomSnackBar.show(
              context: context,
              message: result[0]['message'],
              type: SnackBarType.failure,
              duration: const Duration(seconds: 3),
            );
          }
        }
      }
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAF0),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.shopping_bag,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  const Text(
                    'WiFi Hotspot Package Manager',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),

                  // Subtitle
                  const Text(
                    'Login to manage your packages',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // Phone Number Input
                  CustomTextField(
                    label: 'Phone Number',
                    hintText: '01xxxxxxxxx',
                    controller: phoneController,
                  ),
                  const SizedBox(height: 20),

                  // Password Input
                  CustomTextField(
                    label: 'Password',
                    hintText: '••••••••',
                    isPassword: true,
                    controller: passwordController,
                  ),
                  const SizedBox(height: 34),

                  // Login Button
                  CustomButton(
                    text: 'Login',
                    onPressed: _handleLogin,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
