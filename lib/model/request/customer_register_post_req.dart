// To parse this JSON data, do
//
//     final customerRegisterPostReq = customerRegisterPostReqFromJson(jsonString);

import 'dart:convert';

CustomerRegisterPostReq customerRegisterPostReqFromJson(String str) => CustomerRegisterPostReq.fromJson(json.decode(str));

String customerRegisterPostReqToJson(CustomerRegisterPostReq data) => json.encode(data.toJson());

class CustomerRegisterPostReq {
    String fullname;
    String phone;
    String email;
    String image;
    String password;

    CustomerRegisterPostReq({
        required this.fullname,
        required this.phone,
        required this.email,
        required this.image,
        required this.password,
    });

    factory CustomerRegisterPostReq.fromJson(Map<String, dynamic> json) => CustomerRegisterPostReq(
        fullname: json["fullname"],
        phone: json["phone"],
        email: json["email"],
        image: json["image"],
        password: json["password"],
    );

    Map<String, dynamic> toJson() => {
        "fullname": fullname,
        "phone": phone,
        "email": email,
        "image": image,
        "password": password,
    };
}
