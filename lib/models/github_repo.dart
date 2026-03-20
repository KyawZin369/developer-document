class GithubRepo {
  final String name;
  final String fullName;
  final String? description;
  final String? ownerLogin;
  final DateTime? updatedAt;
  final String? defaultBranch;

  const GithubRepo({
    required this.name,
    required this.fullName,
    this.description,
    this.ownerLogin,
    this.updatedAt,
    this.defaultBranch,
  });

  factory GithubRepo.fromJson(Map<String, dynamic> json) {
    return GithubRepo(
      name: json['name'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      description: json['description'] as String?,
      ownerLogin: json['owner']?['login'] as String?,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'] as String) : null,
      defaultBranch: json['default_branch'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'fullName': fullName,
        'description': description,
        'ownerLogin': ownerLogin,
        'updatedAt': updatedAt?.toIso8601String(),
        'defaultBranch': defaultBranch,
      };
}
