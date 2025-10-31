import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:wifi_hotspot_package_manager/Core/offline_storage.dart';
import 'package:wifi_hotspot_package_manager/Core/router/custom_router.dart';
import 'package:wifi_hotspot_package_manager/Features/Login%20Screen/presentation/login.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_snackbar.dart';
import 'package:wifi_hotspot_package_manager/Shared/logo.dart';

// Reusable Custom AppBar Widget
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String subtitle;
  final bool? enableBackButton;
  final Function? onBackButtonPressed;

  const CustomAppBar({
    super.key,
    required this.subtitle,
    this.enableBackButton,
    this.onBackButtonPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  String _getInitials(String name) {
    List<String> names = name.trim().split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty) {
      return names[0].substring(0, names[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'AZ';
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: enableBackButton ?? false,
      backgroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 70,
      // logo, title, subtitle
      title: Row(
        children: [
          // Logo
          Logo().appbarLogo(),
          const SizedBox(width: 12),
          // Title, subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WiFi Hotspot Package Manager',
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
      // Profile & Popup
      actions: [
        FutureBuilder(
          future: OfflineStorage().retrieveUserInfo(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            } else if (snapshot.hasData) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: PopupMenuButton<String>(
                  offset: const Offset(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: // Profile Logo out of username's two letter
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF2196F3),
                    child: Text(
                      _getInitials((snapshot.data!['u_name'])),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem<String>(
                      enabled: false,
                      child: SizedBox(
                        width: 145,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // username
                            Text(
                              (snapshot.data!['u_name']),
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            // phone number
                            Text(
                              (snapshot.data!['u_phone']),
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            // role
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                (snapshot.data!['u_role']),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const PopupMenuDivider(),
                    // Profile Page
                    PopupMenuItem<String>(
                      value: 'profile',
                      child: Row(
                        children: const [
                          Icon(
                            EvaIcons.person_outline,
                            size: 20,
                            color: Colors.black54,
                          ),
                          SizedBox(width: 12),
                          Text('Profile', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),

                    // Logout
                    PopupMenuItem<String>(
                      value: 'logout',
                      child: GestureDetector(
                        onTap: () async {
                          await OfflineStorage().removeUserInfo();
                          if (context.mounted) {
                            CustomRouter().goto(context, const LoginScreen());
                            CustomSnackBar.show(
                              context: context,
                              message: 'Logout Successful',
                              type: SnackBarType.success,
                              duration: const Duration(seconds: 3),
                            );
                          }
                        },
                        child: Row(
                          children: const [
                            Icon(
                              EvaIcons.log_out_outline,
                              size: 20,
                              color: Colors.red,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Log out',
                              style: TextStyle(fontSize: 14, color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else {
              return const Center(child: Text('Error Loading Data'));
            }
          },
        ),
      ],
    );
  }
}
