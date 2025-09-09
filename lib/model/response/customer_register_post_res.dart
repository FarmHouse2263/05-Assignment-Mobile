import 'dart:convert';

CustomerRegisterPostRes customerRegisterPostResFromJson(String str) =>
    CustomerRegisterPostRes.fromJson(json.decode(str));

String customerRegisterPostResToJson(CustomerRegisterPostRes data) =>
    json.encode(data.toJson());

class CustomerRegisterPostRes {
  final int id;
  final String fullname;
  final String phone;
  final String email;
  final String image;

  CustomerRegisterPostRes({
    required this.id,
    required this.fullname,
    required this.phone,
    required this.email,
    required this.image,
  });

  factory CustomerRegisterPostRes.fromJson(Map<String, dynamic> json) =>
      CustomerRegisterPostRes(
        id: json["id"] ?? 0,
        fullname: json["fullname"] ?? "",
        phone: json["phone"] ?? "",
        email: json["email"] ?? "",
        image: json["image"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "fullname": fullname,
        "phone": phone,
        "email": email,
        "image": image,
      };
}
