
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Device and application information',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 24),

        _buildSectionTitle('Device Information'),
        _buildSettingTile(
          icon: Icons.memory,
          title: 'Device',
          subtitle: 'RainAlert ESP32',
        ),
        _buildSettingTile(
          icon: Icons.sensors,
          title: 'Device ID',
          subtitle: 'RAIN-ESP32-001',
        ),
        _buildSettingTile(
          icon: Icons.wifi,
          title: 'Connectivity',
          subtitle: 'Wi-Fi',
        ),

        const SizedBox(height: 20),

        _buildSectionTitle('Server Information'),
        _buildSettingTile(
          icon: Icons.dns,
          title: 'Backend Server',
          subtitle: ApiService.baseUrl,
        ),

        const SizedBox(height: 20),

        _buildSectionTitle('About Application'),
        _buildSettingTile(
          icon: Icons.water_drop,
          title: 'Application Name',
          subtitle: 'RainAlert',
        ),
        _buildSettingTile(
          icon: Icons.info_outline,
          title: 'Version',
          subtitle: '1.0.0',
        ),

        const SizedBox(height: 30),

        Center(
          child: Column(
            children: [
              const Icon(
                Icons.water_drop,
                color: AppColors.primary,
                size: 38,
              ),
              const SizedBox(height: 8),
              const Text(
                'RainAlert IoT',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Smart Rain Monitoring System',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      elevation: 0,
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppColors.primary,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
