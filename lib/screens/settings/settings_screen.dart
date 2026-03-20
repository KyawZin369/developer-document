import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_styles.dart';
import '../../providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
        ),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          final settings = provider.settings;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader('Display Preferences'),
              const SizedBox(height: 12),
              _buildSettingsCard(
                context,
                children: [
                  _buildSwitchTile(
                    context,
                    title: 'Show commit author',
                    subtitle: 'Display author name on commit cards',
                    value: settings.showCommitAuthor,
                    onChanged: (v) => provider.updateSettings(settings.copyWith(showCommitAuthor: v)),
                  ),
                  const Divider(height: 1),
                  _buildSwitchTile(
                    context,
                    title: 'Show repository name',
                    subtitle: 'Display repo name on commit cards',
                    value: settings.showRepoName,
                    onChanged: (v) => provider.updateSettings(settings.copyWith(showRepoName: v)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Date Format'),
              const SizedBox(height: 12),
              _buildSettingsCard(
                context,
                children: [
                  _buildRadioTile(
                    context,
                    title: 'Relative',
                    subtitle: 'e.g. "3 days ago"',
                    value: 'relative',
                    groupValue: settings.dateFormat,
                    onChanged: () => provider.updateSettings(settings.copyWith(dateFormat: 'relative')),
                  ),
                  const Divider(height: 1),
                  _buildRadioTile(
                    context,
                    title: 'Absolute',
                    subtitle: 'e.g. "Mar 19, 2025 • 14:30"',
                    value: 'absolute',
                    groupValue: settings.dateFormat,
                    onChanged: () => provider.updateSettings(settings.copyWith(dateFormat: 'absolute')),
                  ),
                  const Divider(height: 1),
                  _buildRadioTile(
                    context,
                    title: 'Both',
                    subtitle: 'e.g. "3 days ago • Mar 19"',
                    value: 'both',
                    groupValue: settings.dateFormat,
                    onChanged: () => provider.updateSettings(settings.copyWith(dateFormat: 'both')),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Project List'),
              const SizedBox(height: 12),
              _buildSettingsCard(
                context,
                children: [
                  _buildRadioTile(
                    context,
                    title: 'Cards',
                    subtitle: 'Large cards with descriptions',
                    value: 'cards',
                    groupValue: settings.projectListDisplay,
                    onChanged: () => provider.updateSettings(settings.copyWith(projectListDisplay: 'cards')),
                  ),
                  const Divider(height: 1),
                  _buildRadioTile(
                    context,
                    title: 'List',
                    subtitle: 'Compact list view',
                    value: 'list',
                    groupValue: settings.projectListDisplay,
                    onChanged: () => provider.updateSettings(settings.copyWith(projectListDisplay: 'list')),
                  ),
                  const Divider(height: 1),
                  _buildRadioTile(
                    context,
                    title: 'Compact',
                    subtitle: 'Minimal list',
                    value: 'compact',
                    groupValue: settings.projectListDisplay,
                    onChanged: () => provider.updateSettings(settings.copyWith(projectListDisplay: 'compact')),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Data'),
              const SizedBox(height: 12),
              _buildSettingsCard(
                context,
                children: [
                  ListTile(
                    title: const Text('Commits per page'),
                    subtitle: Text('${settings.commitsPerPage} commits'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: settings.commitsPerPage > 10
                              ? () => provider.updateSettings(
                                    settings.copyWith(commitsPerPage: settings.commitsPerPage - 10),
                                  )
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: settings.commitsPerPage < 100
                              ? () => provider.updateSettings(
                                    settings.copyWith(commitsPerPage: settings.commitsPerPage + 10),
                                  )
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Refresh data'),
                    subtitle: const Text('Reload commits and projects'),
                    leading: const Icon(Icons.refresh),
                    onTap: () => provider.loadData(),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: AppStyles.neumorphicCard(),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primary,
    );
  }

  Widget _buildRadioTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required VoidCallback onChanged,
  }) {
    return RadioListTile<String>(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15)),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      value: value,
      groupValue: groupValue,
      onChanged: (_) => onChanged(),
      activeColor: AppColors.primary,
    );
  }
}
