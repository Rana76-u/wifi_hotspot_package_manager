import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/offline_storage.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Login%20Screen/presentation/login.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_bottom_nav.dart';
import 'package:wifi_hotspot_package_manager/Shared/Loading%20Indicators/lite_loading_indicator.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool isLoggedIn = false;
  bool isLoading = true;

  @override
  void initState() {
    _isLoggedIn();
    super.initState();
  }

  void _isLoggedIn() async {
    isLoggedIn = await OfflineStorage().isLoggedIn();
    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // show snackbar on error
  // show loading
  @override
  Widget build(BuildContext context) {
    try {
      if (isLoading) {
        return const Scaffold(
          body: SafeArea(child: LiteLoadingIndicator(width: 200, height: 200)),
        );
      } else if (isLoggedIn) {
        context.read<PackageGeneratorBloc>().add(LoadPackageStatsEvent());
        return const CustomBottomNav(initialIndex: 0);
      } else {
        return LoginScreen();
      }
    } catch (e) {
      // Fallback UI in case of any errors
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Something went wrong'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  CustomRouter().goto(context, LoginScreen());
                },
                child: const Text('Login Again'),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
