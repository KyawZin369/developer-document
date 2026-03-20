import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_styles.dart';
import '../../models/github_commit.dart';
import '../../models/github_repo.dart';
import '../../models/user_settings.dart';
import '../../providers/app_provider.dart';
import '../auth/login_screen.dart';
import 'project_detail_screen.dart';
import '../settings/settings_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _selectedTab = 0;
  // NOTE: These are GitHub OAuth credentials used by `AuthService.connectGitHub`.
  // Keeping them here matches your existing `login_screen.dart` implementation.
  static const String _githubClientId = 'Ov23limbAzkacOHLhDRr';
  static const String _githubClientSecret = '3c0839f96cfb9ec12bdaf7215d12beb52fecc3ac';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadSettings();
      context.read<AppProvider>().loadData();
    });
  }

  String _getDisplayName() {
    final user = context.read<AppProvider>().authService.currentUser;
    return user?.displayName ?? user?.email?.split('@').first ?? 'User';
  }

  String _formatDate(DateTime date, UserSettings settings) {
    switch (settings.dateFormat) {
      case 'absolute':
        return DateFormat('MMM d, y • HH:mm').format(date);
      case 'both':
        return '${_timeAgo(date)} • ${DateFormat('MMM d').format(date)}';
      default:
        return _timeAgo(date);
    }
  }

  String _timeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays > 0) return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    if (diff.inHours > 0) return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: Text(
          'Hello, ${_getDisplayName()}!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          GestureDetector(
            onTap: () => _showProfileMenu(context),
            child: CircleAvatar(
              backgroundColor: AppColors.primary,
              radius: 20,
              child: Text(
                _getDisplayName().substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.githubToken == null) {
            return _buildConnectGitHubPrompt(context);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildCategoryPill('My commits', _selectedTab == 0, () => setState(() => _selectedTab = 0)),
                    const SizedBox(width: 12),
                    _buildCategoryPill('Projects', _selectedTab == 1, () => setState(() => _selectedTab = 1)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: _selectedTab == 0 ? _buildCommitsTab(provider) : _buildProjectsTab(provider),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: [BoxShadow(color: AppColors.textLight.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home, 'Home', true),
                _buildNavItem(Icons.calendar_today, 'Calendar', false),
                _buildNavItem(Icons.notifications, 'Notifications', false),
                _buildNavItem(Icons.search, 'Search', false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPill(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: AppStyles.pillButton(isSelected: selected),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildConnectGitHubPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppStyles.neumorphicCard(),
              child: Column(
                children: [
                  Icon(Icons.code, size: 64, color: AppColors.primary.withValues(alpha: 0.7)),
                  const SizedBox(height: 24),
                  Text(
                    'Connect GitHub',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sign in with GitHub to view your commits and projects',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        await context.read<AppProvider>().authService.connectGitHub(
                              clientId: _githubClientId,
                              clientSecret: _githubClientSecret,
                            );
                        if (context.mounted) {
                          context.read<AppProvider>().loadData();
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to connect: $e')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.code),
                    label: const Text('Connect with GitHub'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommitsTab(AppProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.loadData(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (provider.commits.isEmpty) {
      return Center(
        child: Text(
          'No commits yet',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text('Progress', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: () => _showDateFilter(context, provider),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: provider.commits.length,
            itemBuilder: (context, i) {
              final commit = provider.commits[i];
              return _buildCommitCard(context, commit, provider.settings);
            },
          ),
        ),
      ],
    );
  }

  void _showDateFilter(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filter', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Select Date'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) provider.setFilterDate(date);
                },
              ),
              ListTile(
                leading: const Icon(Icons.clear),
                title: const Text('Clear filters'),
                onTap: () {
                  provider.clearFilters();
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommitCard(BuildContext context, GithubCommit commit, UserSettings settings) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppStyles.neumorphicCard(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.commit, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    commit.message.split('\n').first,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (settings.showRepoName) ...[
                    const SizedBox(height: 4),
                    Text(commit.repoName, style: Theme.of(context).textTheme.bodySmall),
                  ],
                  if (settings.showCommitAuthor) ...[
                    const SizedBox(height: 2),
                    Text(commit.authorName, style: Theme.of(context).textTheme.bodySmall),
                  ],
                  const SizedBox(height: 4),
                  Text(_formatDate(commit.date, settings), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, color: AppColors.textLight),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsTab(AppProvider provider) {
    if (provider.isLoading && provider.repos.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (provider.repos.isEmpty) {
      return Center(
        child: Text(
          'No projects found',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: provider.repos.length,
      itemBuilder: (context, i) {
        final repo = provider.repos[i];
        return _buildProjectCard(context, repo);
      },
    );
  }

  Widget _buildProjectCard(BuildContext context, GithubRepo repo) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProjectDetailScreen(repo: repo)),
        );
        if (context.mounted) {
          context.read<AppProvider>().selectRepo(null);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: AppStyles.neumorphicCard(),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.folder, color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(repo.name, style: Theme.of(context).textTheme.titleMedium),
                  if (repo.description != null)
                    Text(
                      repo.description!,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool selected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: selected ? AppColors.primary : AppColors.textLight, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: selected ? AppColors.primary : AppColors.textLight, fontSize: 12)),
      ],
    );
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sign Out'),
              onTap: () async {
                await context.read<AppProvider>().authService.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
