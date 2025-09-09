// ignore_for_file: unused_local_variable

// import 'dart:convert';
import 'dart:developer';

import 'package:app2/config/internal_config.dart';
import 'package:app2/model/request/customer_register_post_req.dart';
import 'package:app2/model/response/customer_register_post_res.dart';
// import 'package:app2/model/response/customer_register_post_res.dart';
import 'package:app2/pages/login.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nameCtl = TextEditingController();
  final TextEditingController phoneCtl = TextEditingController();
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController passwordCtl = TextEditingController();
  final TextEditingController confirmPasswordCtl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ลงทะเบียน')),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('ชื่อขนามสกุล')],
                  ),
                  TextField(
                    // decoration: InputDecoration(border: OutlineInputBorder()),
                    controller: nameCtl,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('โทรศัพท์')],
                  ),
                  TextField(
                    // obscureText: true,
                    // decoration: InputDecoration(border: OutlineInputBorder()),
                    controller: phoneCtl,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('อีเมล์')],
                  ),
                  TextField(
                    // obscureText: true,
                    // decoration: InputDecoration(border: OutlineInputBorder()),
                    controller: emailCtl,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('รหัสผ่าน')],
                  ),
                  TextField(
                    // obscureText: true,
                    // decoration: InputDecoration(border: OutlineInputBorder()),
                    controller: passwordCtl,
                    obscureText: true,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('ยืนยันรหัสผ่าน')],
                  ),
                  TextField(
                    // obscureText: true,
                    // decoration: InputDecoration(border: OutlineInputBorder()),
                    controller: confirmPasswordCtl,
                    obscureText: true,
                    decoration: InputDecoration(border: OutlineInputBorder()),
                  ),
                ],
              ),
            ),

            FilledButton(
              onPressed: () {
                register(
                  nameCtl.text,
                  phoneCtl.text,
                  emailCtl.text,
                  passwordCtl.text,
                  // confirmPasswordCtl.text,
                );
              },
              child: const Text('สมัครสมาชิก'),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('หากมีบัญชีอยู่แล้ว?'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginPage()),
                    );
                  },
                  child: const Text('เข้าสู่ระบบ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void register(String fullname, String phone, String email, String password) {
    CustomerRegisterPostReq req = CustomerRegisterPostReq(
      fullname: nameCtl.text,
      phone: phoneCtl.text,
      email: emailCtl.text,
      image: '',
      password: passwordCtl.text,
    );

    http
        .post(
          Uri.parse('$API_ENDPOINT/customers/register'),
          headers: {"Content-Type": "application/json; charset=utf-8"},
          body: customerRegisterPostReqToJson(req),
        )
        .then((response) {
          if (response.statusCode == 200) {
            //ตรวจสอบว่า server ตอบกลับมาด้วยสถานะ HTTP 200
            CustomerRegisterPostRes customerRegisterPostRes =
                customerRegisterPostResFromJson(response.body);

            log('fullname:  ${customerRegisterPostRes.fullname}');
            log('phone: ${customerRegisterPostRes.phone}');
            log('email: ${customerRegisterPostRes.email}');
          }
        });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }
}