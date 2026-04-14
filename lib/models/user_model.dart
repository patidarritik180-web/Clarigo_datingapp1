class UserModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String image;
  final int age;
  final String city;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.image,
    required this.age,
    required this.city,
  });

  // Converts JSON from dummyjson.com API into a UserModel object
  // Interview: this is called a "factory constructor" or "fromJson"
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      phone: json['phone'],
      image: json['image'],
      age: json['age'],
      city: json['address']['city'],
    );
  }

  // Converts UserModel into a Map so SQLite can save it
  // Interview: this is called "toMap" — needed for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'image': image,
      'age': age,
      'city': city,
    };
  }

  // Full name helper — used in UI
  String get fullName => '$firstName $lastName';
}