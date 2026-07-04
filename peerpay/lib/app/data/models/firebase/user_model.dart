import 'package:cloud_firestore/cloud_firestore.dart';

// -----------------------------------------------------------------------------
// Firestore: `users/{uid}` — one document per Firebase Auth user.
// Document ID must equal Firebase Auth `uid`.
//
// Cloud Functions should:
// - Read `peerGroupKey` (or yearOfStudy + faculty + incomeRange) to bucket users
//   for anonymous peer benchmarks.
// - Never expose individual user PII in benchmark aggregates.
// - Treat `profileSetupComplete == true` as eligible for peer comparisons.
// -----------------------------------------------------------------------------

/// Display name for the default institution (v1 is single-school only).
const String kDefaultUniversity = 'Pan-Atlantic University';

/// Short slug for queries, logs, and Cloud Function peer-group paths.
/// Example: `pau_200_sst_50k_100k` if you prefix university later.
const String kDefaultUniversitySlug = 'pau';

/// Academic year used for peer grouping (benchmark cohort).
///
/// Stored in Firestore as `yearOfStudy` slug (e.g. `"200"`).
/// UI shows the human-readable [label] (e.g. `"200 Level"`).
enum YearOfStudy {
  level100('100', '100 Level'),
  level200('200', '200 Level'),
  level300('300', '300 Level'),
  level400('400', '400 Level'),
  level500('500', '500 Level');

  const YearOfStudy(this.slug, this.label);

  /// Firestore / Cloud Functions value.
  final String slug;

  /// Shown in profile setup and profile screen.
  final String label;

  static YearOfStudy? fromLabel(String? label) {
    if (label == null) return null;
    for (final y in YearOfStudy.values) {
      if (y.label == label) return y;
    }
    return null;
  }

  static YearOfStudy? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final y in YearOfStudy.values) {
      if (y.slug == slug) return y;
    }
    return null;
  }
}

/// Faculty / school at the university — part of the peer benchmark cohort.
///
/// Stored in Firestore as `faculty` slug (e.g. `"sst"`).
enum Faculty {
  sst('sst', 'School of Science and Technology (SST)'),
  smss('smss', 'School of Management and Social Sciences (SMSS)'),
  smc('smc', 'School of Media and Communication (SMC)');

  const Faculty(this.slug, this.label);

  final String slug;
  final String label;

  static Faculty? fromLabel(String? label) {
    if (label == null) return null;
    for (final f in Faculty.values) {
      if (f.label == label) return f;
    }
    return null;
  }

  static Faculty? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final f in Faculty.values) {
      if (f.slug == slug) return f;
    }
    return null;
  }
}

/// Self-reported monthly income band — part of the peer benchmark cohort.
///
/// Stored in Firestore as `incomeRange` slug (e.g. `"50k_100k"`).
/// Used so benchmarks compare students with similar spending capacity.
enum IncomeRange {
  below50k('below_50k', 'Below ₦50,000'),
  range50kTo100k('50k_100k', '₦50,000 – ₦100,000'),
  range100kTo200k('100k_200k', '₦100,000 – ₦200,000'),
  range200kTo350k('200k_350k', '₦200,000 – ₦350,000'),
  above350k('above_350k', 'Above ₦350,000');

  const IncomeRange(this.slug, this.label);

  final String slug;
  final String label;

  static IncomeRange? fromLabel(String? label) {
    if (label == null) return null;
    for (final r in IncomeRange.values) {
      if (r.label == label) return r;
    }
    return null;
  }

  static IncomeRange? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final r in IncomeRange.values) {
      if (r.slug == slug) return r;
    }
    return null;
  }
}

/// App user profile stored at `users/{id}` in Firestore.
///
/// Created in two steps:
/// 1. **Minimal doc** after sign-up (`UserModel.minimal`) — email + defaults only.
/// 2. **Completed profile** after profile setup — benchmarking fields + `peerGroupKey`.
class UserModel {
  /// Firebase Auth UID. Same as Firestore document ID (`users/{id}`).
  final String id;

  /// From Firebase Auth. Used for account recovery and display; not shared in benchmarks.
  final String email;

  /// Optional friendly name from profile setup or social sign-in.
  /// Not used in peer benchmark aggregation.
  final String? displayName;

  // --- Benchmarking cohort (peer group) — required after profile setup ---

  /// Student year (e.g. 200 Level). With [faculty] and [incomeRange], defines who
  /// the user is compared against in Cloud Functions.
  final YearOfStudy? yearOfStudy;

  /// Faculty slug (sst, smss, smc).
  final Faculty? faculty;

  /// Monthly income band slug.
  final IncomeRange? incomeRange;

  // --- Institution (v1: always PAU defaults) ---

  /// Full university name. Default [kDefaultUniversity] for v1.
  final String university;

  /// Short code for university (e.g. `pau`). Useful if multi-school is added later.
  final String universitySlug;

  // --- Derived / flags ---

  /// Denormalized key for Cloud Functions and Firestore queries.
  ///
  /// Format: `{year}_{faculty}_{income}` e.g. `200_sst_50k_100k`.
  /// Built by [buildPeerGroupKey]. All users in the same group are benchmark peers.
  final String? peerGroupKey;

  /// `false` until profile setup finishes. Auth gate routes incomplete users to setup.
  /// Cloud Functions should ignore users with `false` when computing peer stats.
  final bool profileSetupComplete;

  /// Set on first `users/{uid}` write (server timestamp from client write).
  final DateTime? createdAt;

  /// Updated on profile completion and future profile edits.
  final DateTime? updatedAt;

  /// User theme preference: 'light', 'dark', or 'system'.
  final String themePreference;

  /// User profile picture asset path.
  final String avatarPath;

  const UserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.yearOfStudy,
    this.faculty,
    this.incomeRange,
    this.university = kDefaultUniversity,
    this.universitySlug = kDefaultUniversitySlug,
    this.peerGroupKey,
    this.profileSetupComplete = false,
    this.createdAt,
    this.updatedAt,
    this.themePreference = 'system',
    this.avatarPath = 'assets/images/pfp-female.png',
  });

  /// Whether the user finished profile setup and can use the main app / benchmarks.
  bool get isProfileComplete => profileSetupComplete;

  /// Builds the canonical peer-group id stored as [peerGroupKey].
  ///
  /// Cloud Functions example:
  /// ```js
  /// const cohort = user.peerGroupKey; // "200_sst_50k_100k"
  /// // Aggregate transactions for all users where peerGroupKey == cohort
  /// ```
  static String buildPeerGroupKey({
    required YearOfStudy yearOfStudy,
    required Faculty faculty,
    required IncomeRange incomeRange,
  }) {
    return '${yearOfStudy.slug}_${faculty.slug}_${incomeRange.slug}';
  }

  /// Doc created immediately after sign-up, before profile setup screen.
  factory UserModel.minimal({
    required String id,
    required String email,
    String? displayName,
  }) {
    return UserModel(
      id: id,
      email: email,
      displayName: displayName,
      profileSetupComplete: false,
    );
  }

  /// Parses a Firestore document. Pass [id] from `DocumentSnapshot.id`.
  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return UserModel(
      id: id,
      email: map['email'] as String? ?? '',
      displayName: map['displayName'] as String?,
      yearOfStudy: YearOfStudy.fromSlug(map['yearOfStudy'] as String?),
      faculty: Faculty.fromSlug(map['faculty'] as String?),
      incomeRange: IncomeRange.fromSlug(map['incomeRange'] as String?),
      university: map['university'] as String? ?? kDefaultUniversity,
      universitySlug: map['universitySlug'] as String? ?? kDefaultUniversitySlug,
      peerGroupKey: map['peerGroupKey'] as String?,
      profileSetupComplete: map['profileSetupComplete'] as bool? ?? false,
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      themePreference: map['themePreference'] as String? ?? 'system',
      avatarPath: map['avatarPath'] as String? ?? 'assets/images/pfp-female.png',
    );
  }

  /// Serializes for Firestore `set` / `update`. Omits null benchmarking fields until set.
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      if (displayName != null && displayName!.isNotEmpty)
        'displayName': displayName,
      if (yearOfStudy != null) 'yearOfStudy': yearOfStudy!.slug,
      if (faculty != null) 'faculty': faculty!.slug,
      if (incomeRange != null) 'incomeRange': incomeRange!.slug,
      'university': university,
      'universitySlug': universitySlug,
      if (peerGroupKey != null) 'peerGroupKey': peerGroupKey,
      'profileSetupComplete': profileSetupComplete,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
      'themePreference': themePreference,
      'avatarPath': avatarPath,
    };
  }

  UserModel copyWith({
    String? email,
    String? displayName,
    YearOfStudy? yearOfStudy,
    Faculty? faculty,
    IncomeRange? incomeRange,
    String? peerGroupKey,
    bool? profileSetupComplete,
    DateTime? updatedAt,
    String? themePreference,
    String? avatarPath,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      faculty: faculty ?? this.faculty,
      incomeRange: incomeRange ?? this.incomeRange,
      university: university,
      universitySlug: universitySlug,
      peerGroupKey: peerGroupKey ?? this.peerGroupKey,
      profileSetupComplete:
          profileSetupComplete ?? this.profileSetupComplete,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      themePreference: themePreference ?? this.themePreference,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
