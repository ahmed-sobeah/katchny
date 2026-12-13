class UserDm {
  static UserDm? currentUser;
  static const String collectionName = 'profiles';

  static const String roleClient = 'client';
  static const String roleCoach = 'coach';
  static const String roleAdmin = 'admin';

  String id;
  String firstName;
  String lastName;
  String email;
  String role;
  String? gender;
  int? age;
  String? fitnessLevel;
  String? photoUrl;
  int? heightCm;
  double? weightKg;
  String? fitnessGoal;

  UserDm({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.role = roleClient,
    this.gender,
    this.age,
    this.fitnessLevel,
    this.photoUrl,
    this.heightCm,
    this.weightKg,
    this.fitnessGoal,
  });

  String get fullName => '$firstName $lastName'.trim();
  bool get needsPersonalInfo =>
      role == roleClient &&
      (age == null || gender == null || fitnessLevel == null);
  bool get isAdmin => role == roleAdmin;
  bool get isCoach => role == roleCoach;

  Map<String, dynamic> toFireStore() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'role': role,
        'gender': gender,
        'age': age,
        'fitness_level': fitnessLevel,
        'photo_url': photoUrl,
        if (heightCm != null) 'height_cm': heightCm,
        if (weightKg != null) 'weight_kg': weightKg,
        if (fitnessGoal != null) 'fitness_goal': fitnessGoal,
      };

  UserDm.fromFireStore(Map<String, dynamic> data)
      : this(
          id: data['id'],
          firstName: data['first_name'] ?? '',
          lastName: data['last_name'] ?? '',
          email: data['email'] ?? '',
          role: data['role'] ?? roleClient,
          gender: data['gender'],
          age: data['age'],
          fitnessLevel: data['fitness_level'],
          photoUrl: data['photo_url'],
          heightCm: (data['height_cm'] as num?)?.toInt(),
          weightKg: (data['weight_kg'] as num?)?.toDouble(),
          fitnessGoal: data['fitness_goal'] as String?,
        );
}
