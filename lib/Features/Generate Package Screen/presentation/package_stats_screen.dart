import 'package:flutter/material.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/Data/package_generator_datasource.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/widgets/header_card.dart';
import 'package:wifi_hotspot_package_manager/Features/Generate%20Package%20Screen/presentation/widgets/package_card.dart';
import 'package:wifi_hotspot_package_manager/Shared/custom_appbar.dart';

class PackageStatsScreen extends StatefulWidget {
  const PackageStatsScreen({super.key});

  @override
  State<PackageStatsScreen> createState() => _PackageStatsScreenState();
}

class _PackageStatsScreenState extends State<PackageStatsScreen> {
  late Future<dynamic> _packageStatsFuture;

  @override
  void initState() {
    super.initState();
    _loadPackageStats();
  }

  void _loadPackageStats() {
    setState(() {
      _packageStatsFuture = PackageGeneratorDatasource().packageStats();
    });
  }

  Future<void> _onRefresh() async {
    _loadPackageStats();
    // Wait for the future to complete
    await _packageStatsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(subtitle: 'Generate Package'),
      backgroundColor: Colors.grey[50],
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  HeaderCard(),
                  const SizedBox(height: 24),
                  // Package Selection Title
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(width: 0.5, color: Colors.grey),
                    ),
                    child: FutureBuilder(
                      future: _packageStatsFuture,
                      builder: (context, snapshot) {
                        // Handle loading state
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        // Handle error state
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Text(
                                'Error: ${snapshot.error}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          );
                        }

                        final packages = snapshot.data as List<dynamic>? ?? [];

                        // Handle empty data
                        if (packages.isEmpty) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text('No packages available'),
                            ),
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Select Package Type',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: packages.length,
                              itemBuilder: (context, index) {
                                final package =
                                    packages[index] as Map<String, dynamic>;
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index < packages.length - 1
                                        ? 12
                                        : 0,
                                  ),
                                  child: PackageCard(
                                    title:
                                        '${package['package_type']} Days Package',
                                    price: '${package['price']} SAR',
                                    available: '${package['count']} available',
                                    packageType: package['package_type']
                                        .toString(),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
