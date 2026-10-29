class UserDm {
  static UserDm? currentUser;
  static const String tableName = 'profiles';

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
  });

  String get fullName => '$firstName $lastName'.trim();
  bool get isAdmin => role == roleAdmin;
  bool get isCoach => role == roleCoach;

  Map<String, dynamic> toJson() => {
        'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'role': role,
        'gender': gender,
        'age': age,
        'fitness_level': fitnessLevel,
        'photo_url': photoUrl,
      };

  UserDm.fromJson(Map<String, dynamic> data)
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
        );
}
