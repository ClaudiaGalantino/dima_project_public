class UserModel {
  final int balance;
  final String email;
  final String id;
  final String authId;
  final String plan;
  final String planId;
  final String number;
  final String name;
  final String surname;
  bool isUser;
  bool? gender;
  bool notificationsEnabled;

  UserModel({
    required this.balance,
    required this.email,
    required this.id,
    required this.authId,
    required this.plan,
    required this.planId,
    required this.number,
    required this.name,
    required this.surname,
    required this.isUser,
    required this.notificationsEnabled,
    this.gender
  });

  factory UserModel.fromFirestore(
      Map<String, dynamic> data, String documentId) {
    return UserModel(
      balance: data['balance'] ?? 0,
      email: data['email'] ?? '',
      id: documentId,
      authId: data['authId'] ?? '',
      plan: data['plan'] ?? '',
      planId: data['planId'] ?? '',
      number: data['number'] ?? '',
      name: data['name'] ?? '',
      isUser: data['isUser'] ?? true,
      surname: data['surname'] ?? '',
      gender: data['gender'] ?? false,
      notificationsEnabled: data['notificationsEnabled'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'balance': balance,
      'email': email,
      'authId': authId,
      'plan': plan,
      'planId': planId,
      'number': number,
      'name': name,
      'surname': surname,
      'isUser': isUser,
      'gender': gender,
      'notificationsEnabled': true,
    };
  }
}
