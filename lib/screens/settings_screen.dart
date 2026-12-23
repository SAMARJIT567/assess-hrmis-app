import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gmda_hr/controllers/controllers.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsController>(
        builder: (context, settingsController, child) {
          return ListView(
            children: [
              // Theme Toggle
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: settingsController.isDarkMode,
                onChanged: (_) => settingsController.toggleTheme(),
              ),

              // Account Management Info
              const ListTile(
                leading: Icon(Icons.admin_panel_settings_outlined),
                title: Text('Account Management'),
                subtitle: Text(
                  'Your employee account is managed by ASSEB HR Administration. Contact HR/IT support for account updates or deactivation.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
