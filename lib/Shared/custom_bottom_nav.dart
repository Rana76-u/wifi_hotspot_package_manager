import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:wifi_hotspot_package_manager/Core/offline_storage.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_bloc.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/bloc/agent_management_event.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/pages/agent_detail_page.dart';
import 'package:wifi_hotspot_package_manager/Features/Agent%20Management%20Screen/presentation/pages/agent_management_page.dart';
import 'package:wifi_hotspot_package_manager/Features/Dashboard/presentation/pages/admin_dashboard.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/screens/package_stats_screen.dart';
import 'package:wifi_hotspot_package_manager/Features/Package%20Management%20Screen/presentation/pages/package_management_screen.dart';

class CustomBottomNav extends StatefulWidget {
  final int initialIndex;
  const CustomBottomNav({super.key, this.initialIndex = 0});

  @override
  State<CustomBottomNav> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<CustomBottomNav>
    with AutomaticKeepAliveClientMixin {
  late int _selectedIndex;
  late PageController _pageController;

  String agentName = '';
  String agentId = '';
  String role = '';

  @override
  void initState() {
    super.initState();
    _getUser();
    _selectedIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  void _getUser() {
    OfflineStorage().retrieveUserInfo().then((value) {
      setState(() {
        agentId = value['u_id'];
        agentName = value['u_name'];
        role = value['u_role'];
      });
    });
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final scaffold = Scaffold(
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        itemCount: role == 'agent' ? 2 : 4,
        itemBuilder: (context, index) {
          if (role == 'agent') {
            switch (index) {
              case 0:
                return PackageStatsScreen();
              case 1:
              default:
                context.read<AgentManagementBloc>().add(
                  LoadAgentDetailsInitialEvent(agentId: agentId),
                );
                return AgentDetailPage(
                  agentId: agentId,
                  agentName: agentName,
                  isCurrentUser: true,
                );
            }
          } else {
            switch (index) {
              case 0:
                return PackageStatsScreen();
              case 1:
                return AdminDashboard();
              case 2:
                return PackageManagementScreen();
              case 3:
              default:
                return AgentManagementScreen();
            }
          }
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: _selectedIndex == 0
                  ? Icon(Icons.bolt_rounded)
                  : Icon(Icons.bolt_outlined),
              label: 'Generate',
            ),
            BottomNavigationBarItem(
              icon: _selectedIndex == 1
                  ? Icon(Icons.space_dashboard_rounded)
                  : Icon(Icons.space_dashboard_outlined),
              label: 'Dashboard',
            ),
            if (role != 'agent') ...[
              BottomNavigationBarItem(
                icon: _selectedIndex == 2
                    ? Icon(EvaIcons.cube)
                    : Icon(EvaIcons.cube_outline),
                label: 'Packages',
              ),
            ],
            if (role != 'agent') ...[
              BottomNavigationBarItem(
                icon: _selectedIndex == 3
                    ? Icon(EvaIcons.people)
                    : Icon(EvaIcons.people_outline),
                label: 'Agents',
              ),
            ],
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          showUnselectedLabels: true,
        ),
      ),
    );

    return scaffold;
  }
}
