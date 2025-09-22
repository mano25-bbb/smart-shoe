import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import '../widgets/foot_painter.dart';

class DetailScreen extends StatefulWidget {
  final String sensorType;
  final List<double> values;
  final Color color;

  const DetailScreen({
    super.key,
    required this.sensorType,
    required this.values,
    required this.color,
  });

  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // مواقع النقاط على صورة القدم
  final List<Offset> sensorPositions = [
    const Offset(0.3, 0.2), // الإصبع الكبير
    const Offset(0.7, 0.3), // الإصبع الصغير
    const Offset(0.5, 0.6), // منتصف القدم
    const Offset(0.5, 0.9), // الكعب
  ];

  ui.Image? _footImage; // متغير لحفظ الصورة
  bool _isImageLoaded = false; // حالة تحميل الصورة

  @override
  void initState() {
    super.initState();
    _loadFootImage(); // تحميل الصورة عند بدء الشاشة
  }

  // دالة لتحميل صورة القدم
  void _loadFootImage() async {
    try {
      final ByteData data = await rootBundle.load('assets/foot.jpg');
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();

      setState(() {
        _footImage = frame.image;
        _isImageLoaded = true;
      });
    } catch (e) {
      print("Failed to load image: $e");
      setState(() {
        _isImageLoaded = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.sensorType.toUpperCase()} Sensors')),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              '${widget.sensorType.toUpperCase()} Values',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('S1: ${widget.values[0].toStringAsFixed(1)}'),
                Text('S2: ${widget.values[1].toStringAsFixed(1)}'),
                Text('S3: ${widget.values[2].toStringAsFixed(1)}'),
                Text('S4: ${widget.values[3].toStringAsFixed(1)}'),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isImageLoaded
                  ? Container(
                      padding: const EdgeInsets.all(20),
                      child: CustomPaint(
                        painter: FootPainter(
                          sensorPositions: sensorPositions,
                          sensorValues: widget.values,
                          dotColor: widget.color,
                          footImage: _footImage, // تمرير الصورة
                        ),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(), // عرض مؤشر التحميل
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
