import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_styles.dart';
import '../../models/github_commit.dart';
import '../../models/github_repo.dart';
import '../../models/user_settings.dart';
import '../../providers/app_provider.dart';

class ProjectDetailScreen extends StatefulWidget {
  final GithubRepo repo;

  const ProjectDetailScreen({super.key, required this.repo});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().selectRepo(widget.repo);
    });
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
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.repo.name,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 18),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildDateSelector(provider),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text('Commits', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _showDatePicker(context, provider),
                      icon: const Icon(Icons.filter_list, size: 18),
                      label: const Text('Filter'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                    : provider.error != null
                        ? Center(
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
                          )
                        : provider.commits.isEmpty
                            ? Center(
                                child: Text(
                                  'No commits in this project',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              )
                            : ListView.builder(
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
        },
      ),
    );
  }

  Widget _buildDateSelector(AppProvider provider) {
    final dates = <DateTime>{};
    for (final c in provider.commits) {
      dates.add(DateTime(c.date.year, c.date.month, c.date.day));
    }
    final sortedDates = dates.toList()..sort((a, b) => b.compareTo(a));

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: sortedDates.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            final isAll = provider.filterDate == null;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => provider.setFilterDate(null),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppStyles.pillButton(isSelected: isAll),
                  alignment: Alignment.center,
                  child: Text(
                    'All',
                    style: TextStyle(
                      color: isAll ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }
          final date = sortedDates[i - 1];
          final isSelected = provider.filterDate != null &&
              provider.filterDate!.year == date.year &&
              provider.filterDate!.month == date.month &&
              provider.filterDate!.day == date.day;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => provider.setFilterDate(date),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: AppStyles.pillButton(isSelected: isSelected),
                alignment: Alignment.center,
                child: Text(
                  DateFormat('d EEE').format(date),
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showDatePicker(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Filter by date', style: Theme.of(context).textTheme.headlineMedium),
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
                title: const Text('Clear filter'),
                onTap: () {
                  provider.setFilterDate(null);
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
    return Container(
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
                if (settings.showCommitAuthor) ...[
                  const SizedBox(height: 4),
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
    );
  }
}
