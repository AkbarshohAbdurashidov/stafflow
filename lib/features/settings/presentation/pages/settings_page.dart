import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:nexflow/core/widgets/main_background.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (Platform.isIOS) {
      return MainBackground(
        child: CupertinoPageScaffold(
          backgroundColor: Colors.transparent,
          navigationBar: const CupertinoNavigationBar(
            middle: Text('Sozlamalar'),
            backgroundColor: Colors.transparent,
            border: null,
          ),
          child: SafeArea(
            child: CupertinoListSection.insetGrouped(
              backgroundColor: Colors.transparent,
              children: [
                CupertinoListTile.notched(
                  leading: const Icon(CupertinoIcons.bell, color: Color(0xFF1A237E)),
                  title: const Text('Bildirishnomalar'),
                  trailing: CupertinoSwitch(value: true, onChanged: (v) {}),
                ),
                CupertinoListTile.notched(
                  leading: const Icon(CupertinoIcons.globe, color: Color(0xFF1A237E)),
                  title: const Text('Til'),
                  additionalInfo: const Text('O\'zbekcha'),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () {},
                ),
                CupertinoListTile.notched(
                  leading: const Icon(CupertinoIcons.moon, color: Color(0xFF1A237E)),
                  title: const Text('Tungi rejim'),
                  trailing: CupertinoSwitch(value: false, onChanged: (v) {}),
                ),
                CupertinoListTile.notched(
                  leading: const Icon(CupertinoIcons.shield, color: Color(0xFF1A237E)),
                  title: const Text('Xavfsizlik'),
                  trailing: const CupertinoListTileChevron(),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MainBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Sozlamalar'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: const Color(0xFF1A237E),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSettingsItem(
              icon: Icons.notifications_active_outlined,
              title: 'Bildirishnomalar',
              trailing: Switch(value: true, onChanged: (v) {}),
            ),
            _buildSettingsItem(
              icon: Icons.language_outlined,
              title: 'Til',
              trailing: const Text('O\'zbekcha', style: TextStyle(color: Colors.black54)),
            ),
            _buildSettingsItem(
              icon: Icons.dark_mode_outlined,
              title: 'Tungi rejim',
              trailing: Switch(value: false, onChanged: (v) {}),
            ),
            _buildSettingsItem(
              icon: Icons.security_outlined,
              title: 'Xavfsizlik',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem({required IconData icon, required String title, Widget? trailing}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF1A237E)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: trailing == null ? () {} : null,
      ),
    );
  }
}
