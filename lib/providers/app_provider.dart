import 'package:flutter/foundation.dart';
import '../models/github_commit.dart';
import '../models/github_repo.dart';
import '../models/user_settings.dart';
import '../services/auth_service.dart';
import '../services/github_service.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final StorageService _storageService = StorageService();

  UserSettings _settings = const UserSettings();
  List<GithubCommit> _commits = [];
  List<GithubRepo> _repos = [];
  GithubRepo? _selectedRepo;
  bool _isLoading = false;
  String? _error;
  DateTime? _filterDate;
  String? _filterRepo;

  AuthService get authService => _authService;
  UserSettings get settings => _settings;
  List<GithubCommit> get commits => _filteredCommits;
  List<GithubRepo> get repos => _repos;
  GithubRepo? get selectedRepo => _selectedRepo;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get filterDate => _filterDate;
  String? get filterRepo => _filterRepo;

  List<GithubCommit> get _filteredCommits {
    var result = List<GithubCommit>.from(_commits);
    if (_filterDate != null) {
      result = result
          .where((c) =>
              c.date.year == _filterDate!.year &&
              c.date.month == _filterDate!.month &&
              c.date.day == _filterDate!.day)
          .toList();
    }
    if (_filterRepo != null) {
      result = result.where((c) => c.repoName == _filterRepo).toList();
    }
    return result;
  }

  void loadSettings() {
    _settings = _storageService.getSettings();
    notifyListeners();
  }

  Future<void> updateSettings(UserSettings newSettings) async {
    _settings = newSettings;
    await _storageService.saveSettings(newSettings);
    notifyListeners();
  }

  void setFilterDate(DateTime? date) {
    _filterDate = date;
    notifyListeners();
  }

  void setFilterRepo(String? repo) {
    _filterRepo = repo;
    notifyListeners();
  }

  void clearFilters() {
    _filterDate = null;
    _filterRepo = null;
    notifyListeners();
  }

  String? get githubToken => _authService.getStoredGitHubToken();

  Future<void> loadData() async {
    final token = _authService.getStoredGitHubToken();
    if (token == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final githubService = GithubService(accessToken: token);

      if (_selectedRepo != null) {
        final cached = _storageService.getCachedCommits('${_selectedRepo!.ownerLogin}/${_selectedRepo!.name}');
        if (cached != null) {
          _commits = cached;
          _isLoading = false;
          notifyListeners();
          return;
        }
        _commits = await githubService.getCommits(
          owner: _selectedRepo!.ownerLogin,
          repo: _selectedRepo!.name,
          perPage: _settings.commitsPerPage,
        );
        await _storageService.cacheCommits(_commits, repoKey: '${_selectedRepo!.ownerLogin}/${_selectedRepo!.name}');
      } else {
        var cached = _storageService.getCachedCommits(null);
        if (cached != null) {
          _commits = cached;
          _isLoading = false;
          notifyListeners();
          return;
        }
        _commits = await githubService.getAllUserCommits(perPage: _settings.commitsPerPage);
        await _storageService.cacheCommits(_commits);
      }

      var cachedRepos = _storageService.getCachedRepos();
      if (cachedRepos != null) {
        _repos = cachedRepos;
      } else {
        _repos = await githubService.getRepositories();
        await _storageService.cacheRepos(_repos);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectRepo(GithubRepo? repo) {
    _selectedRepo = repo;
    _commits = [];
    loadData();
  }
}
