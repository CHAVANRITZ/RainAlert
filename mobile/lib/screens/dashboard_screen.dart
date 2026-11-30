
import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../utils/app_colors.dart';
import '../widgets/status_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? dashboardData;

  Timer? refreshTimer;
  bool isLoading = true;
  bool isRefreshing = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadDashboard();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        loadDashboard();
      },
    );
  }

  Future<void> loadDashboard() async {
    // Prevent multiple API requests from running simultaneously.
    if (isRefreshing) return;

    isRefreshing = true;

    try {
      final result = await ApiService.getDashboardSummary();

      if (!mounted) return;

      setState(() {
        dashboardData = result['data'] ?? result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to connect to the server.';
      });
    } finally {
      isRefreshing = false;
    }
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off,
                size: 55,
                color: AppColors.danger,
              ),
              const SizedBox(height: 16),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                  });
                  loadDashboard();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = dashboardData ?? {};
    final device = data['device'] ?? {};
    final latestReading = data['latestReading'] ?? {};

    final rainStatus = data['currentRainStatus'] ?? 'unknown';
    final deviceStatus = device['status'] ?? 'offline';
    final wifiStatus = device['wifiStatus'] ?? 'disconnected';

    final analogValue = latestReading['analogValue'];
    final digitalValue = latestReading['digitalValue'] ?? '--';

    final isRaining = rainStatus == 'raining';
    final isOnline = deviceStatus == 'online';

    return RefreshIndicator(
      onRefresh: loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RainAlert Dashboard',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Live rain monitoring overview',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),

            // Current rain status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isRaining
                    ? AppColors.danger
                    : AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENT RAIN STATUS',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        isRaining
                            ? Icons.water_drop
                            : Icons.wb_sunny,
                        color: Colors.white,
                        size: 42,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          rainStatus == 'unknown'
                              ? 'No Data'
                              : isRaining
                                  ? 'Raining'
                                  : 'No Rain',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Device Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: StatusCard(
                    title: 'ESP32 Status',
                    value: deviceStatus.toString().toUpperCase(),
                    icon: Icons.memory,
                    color: isOnline
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatusCard(
                    title: 'Wi-Fi Status',
                    value: wifiStatus.toString().toUpperCase(),
                    icon: Icons.wifi,
                    color: wifiStatus == 'connected'
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Latest Sensor Reading',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: StatusCard(
                    title: 'Digital Value',
                    value: digitalValue.toString(),
                    icon: Icons.sensors,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatusCard(
                    title: 'Analog Value',
                    value: analogValue?.toString() ?? 'N/A',
                    icon: Icons.analytics_outlined,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            const Text(
              'Activity Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: StatusCard(
                    title: 'Total Readings',
                    value: '${data['totalReadings'] ?? 0}',
                    icon: Icons.bar_chart,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatusCard(
                    title: 'Total Alerts',
                    value: '${data['totalAlerts'] ?? 0}',
                    icon: Icons.notifications_active_outlined,
                    color: AppColors.warning,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Center(
              child: TextButton.icon(
                onPressed: loadDashboard,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
