
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/alert_model.dart';
import '../services/api_service.dart';
import '../utils/app_colors.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<AlertModel> alerts = [];

  Timer? refreshTimer;

  bool isLoading = true;
  bool isRefreshing = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    loadAlerts();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        loadAlerts();
      },
    );
  }

  Future<void> loadAlerts() async {
    // Prevent overlapping API requests.
    if (isRefreshing) return;

    isRefreshing = true;

    try {
      final result = await ApiService.getAlerts();

      if (!mounted) return;

      setState(() {
        alerts = result
            .map((item) => AlertModel.fromJson(item))
            .toList();

        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load alerts. Please try again.';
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

  Future<void> markAsRead(String id) async {
    try {
      await ApiService.markAlertAsRead(id);
      await loadAlerts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update alert.'),
        ),
      );
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await ApiService.markAllAlertsAsRead();
      await loadAlerts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to update alerts.'),
        ),
      );
    }
  }

  String formatDate(DateTime date) {
    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year} '
        '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount =
        alerts.where((alert) => !alert.isRead).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alerts',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Rain monitoring notifications',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (unreadCount > 0)
                TextButton(
                  onPressed: markAllAsRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
        ),

        if (!isLoading && errorMessage == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '$unreadCount unread alert(s)',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          ),

        const SizedBox(height: 12),

        Expanded(
          child: Builder(
            builder: (context) {
              if (isLoading) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (errorMessage != null) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                          });

                          loadAlerts();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (alerts.isEmpty) {
                return RefreshIndicator(
                  onRefresh: loadAlerts,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Icon(
                        Icons.notifications_none,
                        size: 65,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(height: 16),
                      Center(
                        child: Text(
                          'No alerts yet',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: loadAlerts,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: alerts.length,
                  itemBuilder: (context, index) {
                    final alert = alerts[index];

                    final isRainStarted =
                        alert.alertType == 'rain_started';

                    return Card(
                      color: alert.isRead
                          ? AppColors.surface
                          : AppColors.primary.withValues(alpha: 0.06),
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(
                          color: AppColors.border,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: CircleAvatar(
                          backgroundColor: isRainStarted
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : AppColors.success.withValues(alpha: 0.12),
                          child: Icon(
                            isRainStarted
                                ? Icons.water_drop
                                : Icons.wb_sunny,
                            color: isRainStarted
                                ? AppColors.primary
                                : AppColors.success,
                          ),
                        ),
                        title: Text(
                          alert.message,
                          style: TextStyle(
                            fontWeight: alert.isRead
                                ? FontWeight.w500
                                : FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Text(
                            formatDate(alert.triggeredAt),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        trailing: alert.isRead
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 20,
                              )
                            : IconButton(
                                tooltip: 'Mark as read',
                                icon: const Icon(
                                  Icons.mark_email_read_outlined,
                                  color: AppColors.primary,
                                ),
                                onPressed: () => markAsRead(alert.id),
                              ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
