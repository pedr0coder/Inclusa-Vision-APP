class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final int age;
  final String disability;
  final bool isAnonymous;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.age,
    required this.disability,
    this.isAnonymous = false,
  });

  UserModel copyWith({
    String? id, String? name, String? email,
    String? phone, int? age, String? disability, bool? isAnonymous,
  }) {
    return UserModel(
      id: id ?? this.id, name: name ?? this.name,
      email: email ?? this.email, phone: phone ?? this.phone,
      age: age ?? this.age, disability: disability ?? this.disability,
      isAnonymous: isAnonymous ?? this.isAnonymous,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'email': email, 'phone': phone,
    'age': age, 'disability': disability, 'isAnonymous': isAnonymous,
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] ?? '', name: map['name'] ?? '',
    email: map['email'] ?? '', phone: map['phone'] ?? '',
    age: map['age'] ?? 0, disability: map['disability'] ?? '',
    isAnonymous: map['isAnonymous'] ?? false,
  );

  factory UserModel.anonymous() => const UserModel(
    id: 'anonymous', name: 'Usuário Anônimo',
    email: '', phone: '', age: 0,
    disability: 'Não informado', isAnonymous: true,
  );
}
