import 'dart:developer';
// import 'package:app2/config/config.dart';
import 'package:app2/config/config.dart';
import 'package:app2/config/internal_config.dart';
import 'package:app2/model/response/trip_get_res.dart';
import 'package:app2/pages/profile.dart';
import 'package:app2/pages/trip.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Showtrip extends StatefulWidget {
  int cid = 0;
  Showtrip({super.key, required this.cid});

  @override
  State<Showtrip> createState() => _ShowtripState();
}

class _ShowtripState extends State<Showtrip> {
  String url = '';
  List<TripGetResponse> tripGetResponse = [];
  late Future<void> loadData;

  @override
  void initState() {
    super.initState();
    // Configuration.getConfig().then((config) {
    //   url = config['apiEndpoint'];
    // });
    // getTrips();
    loadData = loadDataAsyne();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการทริป'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              log(value);
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(idx: widget.cid),
                  ),
                );
              } else if (value == 'logout') {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Text('ข้อมูลส่วนตัว'),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('ออกจากระบบ'),
              ),
            ],
          ),
        ],
      ),

      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshop) {
          if (snapshop.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ปลายทาง', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 10),

                /// ปุ่มเลือกโซนใช้ SingleChildScrollView ป้องกันล้น
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilledButton(
                        onPressed: () => getTrips(),
                        child: const Text('ทั้งหมด'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => getTrips(zone: 'เอเชีย'),
                        child: const Text('เอเชีย'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => getTrips(zone: 'ยุโรป'),
                        child: const Text('ยุโรป'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => getTrips(zone: 'อเมริกา'),
                        child: const Text('อเมริกา'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => getTrips(zone: 'ประเทศไทย'),
                        child: const Text('ประเทศไทย'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                /// รายการทริป
                Expanded(
                  child: ListView.builder(
                    itemCount: tripGetResponse.length,
                    itemBuilder: (context, index) {
                      final trip = tripGetResponse[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trip.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      trip.coverimage,
                                      width: 120,
                                      height: 90,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              width: 120,
                                              height: 90,
                                              color: Colors.grey[300],
                                              child: const Icon(
                                                Icons.broken_image,
                                                size: 40,
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'ประเทศ: ${trip.country}',
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          'ราคา: ${trip.price}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          'โซน: ${trip.destinationZone}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: FilledButton(
                                            onPressed: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    TripPage(idx: trip.idx),
                                              ),
                                            ),
                                            child: const Text(
                                              'รายละเอียดเพิ่มเติม',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  getTrips({String? zone}) async {
    var res = await http.get(Uri.parse('$API_ENDPOINT/trips'));
    List<TripGetResponse> allTrips = tripGetResponseFromJson(res.body);

    setState(() {
      if (zone != null) {
        tripGetResponse = allTrips
            .where((trip) => trip.destinationZone == zone)
            .toList();
      } else {
        tripGetResponse = allTrips;
      }
      log('Filtered trips count: ${tripGetResponse.length}');
    });
  }

  Future<void> loadDataAsyne() async {
    var config = await Configuration.getConfig();
    url = config['apiEndpoint'];

    var res = await http.get(Uri.parse('$API_ENDPOINT/trips'));
    log(res.body);
    tripGetResponse = tripGetResponseFromJson(res.body);
    log(TripGetResponse.length.toString());
    log(tripGetResponse.toString());
  }
}
