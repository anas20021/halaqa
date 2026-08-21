class Teacher {
  final String id;
  final String name;
  final String familyName;
  final String? nameEn;
  final String? familyNameEn;
  final String gender; // ذكر / أنثى
  final String phone;
  final String? email;
  final List<String> circleIds;
  final bool isMarried;
  final String? birthDate;
  final String? address;
  final String? job;
  final String? qualification;
  final String? ijazas;
  final bool showOnWebsite;
  final String username;
  final String? password; // Only used during creation
  final String? profileImageUrl;
  final String? idNumber;
  final String? idType;
  final String? cvUrl;

  Teacher({
    required this.id,
    required this.name,
    required this.familyName,
    this.nameEn,
    this.familyNameEn,
    required this.gender,
    required this.phone,
    this.email,
    required this.circleIds,
    this.isMarried = false,
    this.birthDate,
    this.address,
    this.job,
    this.qualification,
    this.ijazas,
    this.showOnWebsite = true,
    required this.username,
    this.password,
    this.profileImageUrl,
    this.idNumber,
    this.idType,
    this.cvUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'familyName': familyName,
      'nameEn': nameEn,
      'familyNameEn': familyNameEn,
      'gender': gender,
      'phone': phone,
      'email': email,
      'circleIds': circleIds,
      'isMarried': isMarried,
      'birthDate': birthDate,
      'address': address,
      'job': job,
      'qualification': qualification,
      'ijazas': ijazas,
      'showOnWebsite': showOnWebsite,
      'username': username,
      'profileImageUrl': profileImageUrl,
      'idNumber': idNumber,
      'idType': idType,
      'cvUrl': cvUrl,
    };
  }

  factory Teacher.fromMap(Map<String, dynamic> map, String id) {
    return Teacher(
      id: id,
      name: map['name'] ?? '',
      familyName: map['familyName'] ?? '',
      nameEn: map['nameEn'],
      familyNameEn: map['familyNameEn'],
      gender: map['gender'] ?? 'ذكر',
      phone: map['phone'] ?? '',
      email: map['email'],
      circleIds: List<String>.from(map['circleIds'] ?? []),
      isMarried: map['isMarried'] ?? false,
      birthDate: map['birthDate'],
      address: map['address'],
      job: map['job'],
      qualification: map['qualification'],
      ijazas: map['ijazas'],
      showOnWebsite: map['showOnWebsite'] ?? true,
      username: map['username'] ?? '',
      profileImageUrl: map['profileImageUrl'],
      idNumber: map['idNumber'],
      idType: map['idType'],
      cvUrl: map['cvUrl'],
    );
  }
}
