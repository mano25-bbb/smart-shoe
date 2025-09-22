import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:async'; // تمت الإضافة هنا

class BluetoothScreen extends StatefulWidget {
  final Function(List<double>, List<double>, List<double>) onDataReceived;

  const BluetoothScreen({super.key, required this.onDataReceived});

  @override
  _BluetoothScreenState createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  List<BluetoothDevice> devices = [];
  bool isScanning = false;
  BluetoothDevice? connectedDevice;
  StreamSubscription? _scanResultsSubscription; // تم التصحيح هنا
  StreamSubscription? _adapterStateSubscription; // تم التصحيح هنا
  String statusMessage = 'جار التهيئة...';

  @override
  void initState() {
    super.initState();
    _initBluetooth();
  }

  Future<void> _initBluetooth() async {
    // التحقق من دعم البلوتوث
    if (!await FlutterBluePlus.isSupported) {
      setState(() => statusMessage = 'الجهاز لا يدعم البلوتوث');
      return;
    }

    // التحقق من حالة البلوتوث
    BluetoothAdapterState currentState =
        await FlutterBluePlus.adapterState.first;
    if (currentState == BluetoothAdapterState.on) {
      setState(() => statusMessage = 'جاهز للمسح');
    } else {
      setState(() => statusMessage = 'يجب تشغيل البلوتوث');
    }
  }

  void _startScan() async {
    if (isScanning) return;

    // التحقق من حالة البلوتوث
    BluetoothAdapterState state = await FlutterBluePlus.adapterState.first;
    if (state != BluetoothAdapterState.on) {
      setState(() => statusMessage = 'يجب تشغيل البلوتوث أولاً');
      return;
    }

    setState(() {
      isScanning = true;
      devices.clear();
      statusMessage = 'جار البحث عن الأجهزة...';
    });

    try {
      // استمع إلى نتائج المسح
      _scanResultsSubscription = FlutterBluePlus.scanResults.listen(
        (results) {
          setState(() {
            for (ScanResult result in results) {
              // عرض جميع الأجهزة (حتى تلك بدون أسماء)
              if (!devices.any(
                (device) => device.remoteId == result.device.remoteId,
              )) {
                devices.add(result.device);
              }
            }
            statusMessage = 'تم العثور على ${devices.length} جهاز';
          });
        },
        onError: (error) {
          setState(() => statusMessage = 'خطأ في المسح: $error');
        },
      );

      // بدء المسح
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    } catch (e) {
      setState(() {
        isScanning = false;
        statusMessage = 'خطأ في بدء المسح: $e';
      });
    }
  }

  void _stopScan() {
    try {
      FlutterBluePlus.stopScan();
      _scanResultsSubscription?.cancel();
      setState(() {
        isScanning = false;
        statusMessage = 'تم إيقاف المسح';
      });
    } catch (e) {
      setState(() => statusMessage = 'خطأ في إيقاف المسح: $e');
    }
  }

  void _connectToDevice(BluetoothDevice device) async {
    setState(
      () => statusMessage =
          'جار الاتصال بـ ${device.name.isNotEmpty ? device.name : "الجهاز"}...',
    );

    try {
      // الاتصال بالجهاز
      await device.connect(timeout: const Duration(seconds: 15));

      setState(() {
        connectedDevice = device;
        statusMessage =
            'متصل بـ ${device.name.isNotEmpty ? device.name : "الجهاز"}';
      });

      // اكتشاف الخدمات
      List<BluetoothService> services = await device.discoverServices();

      for (BluetoothService service in services) {
        for (BluetoothCharacteristic characteristic
            in service.characteristics) {
          if (characteristic.properties.notify) {
            // الاشتراك في الإشعارات
            await characteristic.setNotifyValue(true);
            characteristic.value.listen((value) {
              _processSensorData(value);
            });
          }
        }
      }

      // العودة إلى الشاشة الرئيسية بعد ثانيتين
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => statusMessage = 'فشل الاتصال: $e');
      // محاولة فصل الجهاز في حالة الفشل
      try {
        await device.disconnect();
      } catch (disconnectError) {
        print("Error disconnecting: $disconnectError");
      }
    }
  }

  void _processSensorData(List<int> data) {
    try {
      String dataString = String.fromCharCodes(data);
      print("البيانات المستلمة: $dataString");

      // تقسيم البيانات (مثال: "T:25.5,26.0,24.8,25.2|P:100,101,102,103|B:50,51,52,53")
      List<String> parts = dataString.split('|');
      List<double> tempValues = [0.0, 0.0, 0.0, 0.0];
      List<double> pressValues = [0.0, 0.0, 0.0, 0.0];
      List<double> bioValues = [0.0, 0.0, 0.0, 0.0];

      for (String part in parts) {
        if (part.startsWith('T:')) {
          List<String> values = part.substring(2).split(',');
          for (int i = 0; i < values.length && i < 4; i++) {
            tempValues[i] = double.tryParse(values[i]) ?? 0.0;
          }
        } else if (part.startsWith('P:')) {
          List<String> values = part.substring(2).split(',');
          for (int i = 0; i < values.length && i < 4; i++) {
            pressValues[i] = double.tryParse(values[i]) ?? 0.0;
          }
        } else if (part.startsWith('B:')) {
          List<String> values = part.substring(2).split(',');
          for (int i = 0; i < values.length && i < 4; i++) {
            bioValues[i] = double.tryParse(values[i]) ?? 0.0;
          }
        }
      }

      widget.onDataReceived(tempValues, pressValues, bioValues);
    } catch (e) {
      print("خطأ في معالجة البيانات: $e");
    }
  }

  void _disconnectDevice() async {
    if (connectedDevice != null) {
      try {
        await connectedDevice!.disconnect();
        setState(() {
          connectedDevice = null;
          statusMessage = 'تم فصل الاتصال';
        });
      } catch (e) {
        setState(() => statusMessage = 'خطأ في الفصل: $e');
      }
    }
  }

  @override
  void dispose() {
    _scanResultsSubscription?.cancel();
    _adapterStateSubscription?.cancel();
    _stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات البلوتوث'),
        actions: [
          if (connectedDevice != null)
            IconButton(
              icon: const Icon(Icons.bluetooth_disabled),
              onPressed: _disconnectDevice,
              tooltip: 'فصل الاتصال',
            ),
        ],
      ),
      body: Column(
        children: [
          // حالة التطبيق
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  children: [
                    Text(
                      statusMessage,
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                          onPressed: isScanning ? _stopScan : _startScan,
                          child: Text(isScanning ? 'إيقاف المسح' : 'بدء المسح'),
                        ),
                        if (connectedDevice != null)
                          Chip(
                            label: Text(
                              'متصل: ${connectedDevice!.name.isNotEmpty ? connectedDevice!.name : 'جهاز غير معروف'}',
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.green,
                          )
                        else
                          const Chip(
                            label: Text(
                              'غير متصل',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.red,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // قائمة الأجهزة
          Expanded(
            child: devices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.bluetooth,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isScanning
                              ? 'جار البحث عن الأجهزة...'
                              : 'لم يتم العثور على أجهزة',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      BluetoothDevice device = devices[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.bluetooth),
                          title: Text(
                            device.name.isNotEmpty
                                ? device.name
                                : 'جهاز غير معروف',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('ID: ${device.remoteId}'),
                          trailing: ElevatedButton(
                            onPressed: () => _connectToDevice(device),
                            child: const Text('اتصال'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
