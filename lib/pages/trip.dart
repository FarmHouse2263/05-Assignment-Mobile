import 'dart:convert';
import 'package:app2/model/response/trip_id_get_res.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app2/config/internal_config.dart';

class TripPage extends StatefulWidget {
  final int idx;
  const TripPage({super.key, required this.idx});

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  List<TripIdGetResponse> tripList = [];
  late Future<void> loadData;

  @override
  void initState() {
    super.initState();
    loadData = loadDataAsync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('รายละเอียดทริป')),
      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'));
          }

          if (tripList.isEmpty) {
            return const Center(child: Text('ไม่พบข้อมูลทริป'));
          }

          final trip = tripList[0];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trip.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    trip.coverimage,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: double.infinity,
                      height: 200,
                      color: Colors.grey[300],
                      child: const Icon(Icons.broken_image, size: 60),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Text('ประเทศ: ${trip.country}'),
                Text('ราคา: ${trip.price} บาท'),
                Text('โซน: ${trip.destinationZone}'),
                Text('ระยะเวลา: ${trip.duration} วัน'),
                const SizedBox(height: 16),

                const Text(
                  'รายละเอียด',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(trip.detail),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: FilledButton(
                      onPressed: () {
                        upDateTrip();
                      },
                      child: const Text('จองเลย'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> loadDataAsync() async {
    try {
      var res = await http.get(Uri.parse('$API_ENDPOINT/trips/${widget.idx}'));

      final Map<String, dynamic> data = json.decode(res.body);
      tripList = [TripIdGetResponse.fromJson(data)];
    } catch (e) {
      rethrow;
    }
  }

  void upDateTrip() {}
}
