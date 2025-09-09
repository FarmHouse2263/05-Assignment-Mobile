import 'dart:developer';
import 'package:app2/config/config.dart';
import 'package:app2/config/internal_config.dart';
import 'package:app2/model/request/customer_login_post_req.dart'
    show CustomerLoginPostRequest, customerLoginPostRequestToJson;
import 'package:app2/model/response/customers_login_post_res.dart';
import 'package:app2/pages/showtrip.dart';
import 'package:http/http.dart' as http;
import 'package:app2/pages/register.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController phoneCtl = TextEditingController();
  TextEditingController passwordCtl = TextEditingController();
  String url = '';
  @override
  void initState() {
    super.initState();
    Configuration.getConfig().then((config) {
      url = config['apiEndpoint'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Column(
          children: [
            GestureDetector(
              onDoubleTap: () {
                log('Double tapped on logo');
              },
              child: Image.asset('assets/images/22.jpg'),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [Text('หมายเลขโทรศัพท์')],
                  ),
                  TextField(
                    controller: phoneCtl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(width: 1),
                      ),
                    ),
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
                    controller: passwordCtl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(width: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => register(),
                  child: const Text(
                    'ลงทะเบียนใหม่',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
                // FilledButton(onPressed: () {
                //   log('เข้าสู่ระบบ');
                // }, child: Text('เข้าสู่ระบบ')),
                FilledButton(
                  onPressed: () {
                    // login('user', '123');
                    login(phoneCtl.text, passwordCtl.text);
                  },
                  child: const Text(
                    'เข้าสู่ระบบ',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void register() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  void login(String username, String password) {
    // var data = {"phone": "0817399999", "password": "1111"};
    CustomerLoginPostRequest res = CustomerLoginPostRequest(
      phone: phoneCtl.text,
      password: phoneCtl.text,
      // phone: "0817399999",
      // password: "1111",
    );
    http
        .post(
          Uri.parse("$API_ENDPOINT/customers/login"),
          headers: {"Content-Type": "application/json; charset=utf-8"},
          body: customerLoginPostRequestToJson(res),
        )
        .then((value) {
          log(value.body);
          CustomerLoginPostres customerLoginPostResponse =
              customerLoginPostresFromJson(value.body);
          log('username : ${customerLoginPostResponse.customer.fullname}');
          log('Email : ${customerLoginPostResponse.customer.email}');
          log('ID : ${customerLoginPostResponse.customer.idx.toString()}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  Showtrip(cid: customerLoginPostResponse.customer.idx),
            ),
          );
        })
        .catchError((error) {
          log('Error $error');
        });
  }
}
