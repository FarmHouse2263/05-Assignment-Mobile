import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:app2/config/config.dart';
import 'package:app2/model/response/CustomerIdxGetResponse.dart';
import 'package:http/http.dart' as http;

class ProfilePage extends StatefulWidget {
  int idx = 0;
  ProfilePage({super.key, required this.idx});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<void> loadData;
  late CustomerIdxGetResponse customeridxgetresponse;

  TextEditingController nameCtl = TextEditingController();
  TextEditingController phoneCtl = TextEditingController();
  TextEditingController emailCtl = TextEditingController();
  TextEditingController imageCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    log('Customer id: ${widget.idx}');

    return Scaffold(
      appBar: AppBar(
        title: const Text('ข้อมูลส่วนตัว'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              log(value);
              if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (context) => SimpleDialog(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text(
                          'ยืนยันการยกเลิกสมาชิก?',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text('ปิด'),
                          ),
                          FilledButton(
                            onPressed: delete,
                            child: const Text('ยืนยัน'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text('ยกเลิกสมาชิก'),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Column(
                children: [
                  // รูปอยู่กลาง
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0, bottom: 8),
                    child: customeridxgetresponse.image.isNotEmpty
                        ? Image.network(
                            customeridxgetresponse.image,
                            width: 150,
                          )
                        : const Icon(Icons.account_circle, size: 150),
                  ),

                  // ข้อมูลผู้ใช้ (ชิดซ้าย)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Text(
                        //   'ชื่อผู้ใช้ : ${nameCtl.text}',
                        //   style: const TextStyle(fontSize: 18),
                        // ),
                        // const SizedBox(height: 8),
                        // Text(
                        //   'เบอร์โทรศัพท์ : ${phoneCtl.text}',
                        //   style: const TextStyle(fontSize: 18),
                        // ),
                        // const SizedBox(height: 8),
                        // Text(
                        //   'อีเมล : ${emailCtl.text}',
                        //   style: const TextStyle(fontSize: 18),
                        // ),
                        TextField(
                          controller: nameCtl, // ตัวแปร TextEditingController
                          decoration: const InputDecoration(
                            labelText: 'ชื่อ-นามสกุล', // ข้อความกำกับด้านบน
                            // border: OutlineInputBorder(),
                          ),
                        ),
                        TextField(
                          controller: phoneCtl,
                          decoration: const InputDecoration(
                            labelText: 'หมายเลขโทรศัพท์',
                          ),
                        ),

                        TextField(
                          controller: emailCtl,
                          decoration: const InputDecoration(
                            labelText: 'อีเมล์',
                          ),
                        ),

                        TextField(
                          controller: imageCtl,
                          decoration: const InputDecoration(
                            labelText: 'รูปภาพ',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: FilledButton(
                      onPressed: () => update(),
                      child: Text('บันทึกข้อมูล'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> loadDataAsync() async {
    log(widget.idx.toString());
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];
    var res = await http.get(Uri.parse('$url/customers/${widget.idx}'));
    log('ข้อมูลผู้ใช้ : ${res.body}');
    customeridxgetresponse = customerIdxGetResponseFromJson(res.body);
    nameCtl.text = customeridxgetresponse.fullname;
    phoneCtl.text = customeridxgetresponse.phone;
    emailCtl.text = customeridxgetresponse.email;
    imageCtl.text = customeridxgetresponse.image;
  }

  void update() async {
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];

    var json = {
      "fullname": nameCtl.text,
      "phone": phoneCtl.text,
      "email": emailCtl.text,
      "image": imageCtl.text,
    };
    // Not using the model, use jsonEncode() and jsonDecode()
    try {
      var res = await http.put(
        Uri.parse('$url/customers/${widget.idx}'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(json),
      );
      log(res.body);
      var result = jsonDecode(res.body);
      // Need to know json's property by reading from API Tester
      log(result['message']);
    } catch (err) {}

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('สำเร็จ'),
        content: const Text('บันทึกข้อมูลเรียบร้อย'),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }

  void delete() async {
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];

    var res = await http.delete(Uri.parse('$url/customers/${widget.idx}'));
    log(res.statusCode.toString());

    if (res.statusCode == 200) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('สำเร็จ'),
          content: Text('ลบข้อมูลสำเร็จ'),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('ปิด'),
            ),
          ],
        ),
      ).then((s) {
        Navigator.popUntil(context, (route) => route.isFirst);
      });
    } else {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ผิดพลาด'),
          content: Text('ลบข้อมูลไม่สำเร็จ'),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('ปิด'),
            ),
          ],
        ),
      );
    }
  }
}
