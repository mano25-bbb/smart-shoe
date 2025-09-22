import 'package:flutter/material.dart';
import 'bluetooth_screen.dart';
import 'detail_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // بيانات الاستشعار
  List<double> temperatureValues = [0.0, 0.0, 0.0, 0.0];
  List<double> pressureValues = [0.0, 0.0, 0.0, 0.0];
  List<double> bioimpedanceValues = [0.0, 0.0, 0.0, 0.0];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Foot Health Monitor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      BluetoothScreen(onDataReceived: _processSensorData),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSensorCard(
              context: context,
              title: 'Temperature',
              icon: Icons.favorite,
              values: temperatureValues,
              color: Colors.red,
              sensorType: 'temperature',
            ),
            const SizedBox(height: 20),
            _buildSensorCard(
              context: context,
              title: 'Pressurttttttte',
              icon: Icons.monitor_heart,
              values: pressureValues,
              color: Colors.blue,
              sensorType: 'pressure',
            ),
            const SizedBox(height: 20),
            _buildSensorCard(
              context: context,
              title: 'Bioimpedance',
              icon: Icons.show_chart,
              values: bioimpedanceValues,
              color: Colors.black,
              sensorType: 'bioimpedance',
            ),
          ],
        ),
      ),
    );
  }

  void _processSensorData(
    List<double> tempValues,
    List<double> pressValues,
    List<double> bioValues,
  ) {
    setState(() {
      temperatureValues = tempValues;
      pressureValues = pressValues;
      bioimpedanceValues = bioValues;
    });
  }

  Widget _buildSensorCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required List<double> values,
    required Color color,
    required String sensorType,
  }) {
    return Card(
      elevation: 5,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(
                sensorType: sensorType,
                values: values,
                color: color,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('S1: ${values[0].toStringAsFixed(1)}'),
                  Text('S2: ${values[1].toStringAsFixed(1)}'),
                  Text('S3: ${values[2].toStringAsFixed(1)}'),
                  Text('S4: ${values[3].toStringAsFixed(1)}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
