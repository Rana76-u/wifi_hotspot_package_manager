import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wifi_hotspot_package_manager/Core/theme/app_theme.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/bloc/dashboard_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/bloc/package_generator_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Login%20Screen/presentation/auth_gate.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/bloc/package_management_event.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => PackageGeneratorBloc()),
        BlocProvider(
          create: (context) => DashboardBloc()..add(LoadDashboardInitialData()),
        ),
        BlocProvider(
          create: (context) =>
              PackageManagementBloc()..add(LoadPackageManagementInitialData()),
        ),
        BlocProvider(
          create: (context) => AgentManagementBloc()..add(LoadAgentsEvent()),
        ),
      ],
      child: MaterialApp(
        title: 'Package Manager App',
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
