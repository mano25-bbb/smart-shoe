// lib/models/sensor_data.dart

class SensorData {
  // قيم الحرارة من 4 مستشعرات
  final List<double> temperatureValues;

  // قيم الضغط من 4 مستشعرات
  final List<double> pressureValues;

  // قيم المعاوقة الحيوية من 4 مستشعرات
  final List<double> bioimpedanceValues;

  // وقت أخذ القراءة
  final DateTime timestamp;

  // constructor أساسي
  SensorData({
    required this.temperatureValues,
    required this.pressureValues,
    required this.bioimpedanceValues,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // constructor بقيم افتراضية
  SensorData.defaultValues()
    : temperatureValues = [0.0, 0.0, 0.0, 0.0],
      pressureValues = [0.0, 0.0, 0.0, 0.0],
      bioimpedanceValues = [0.0, 0.0, 0.0, 0.0],
      timestamp = DateTime.now();

  // تحويل البيانات إلى خريطة (Map) للتخزين أو الإرسال
  Map<String, dynamic> toMap() {
    return {
      'temperature': temperatureValues,
      'pressure': pressureValues,
      'bioimpedance': bioimpedanceValues,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // إنشاء كائن SensorData من خريطة (Map)
  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      temperatureValues: List<double>.from(
        map['temperature'] ?? [0.0, 0.0, 0.0, 0.0],
      ),
      pressureValues: List<double>.from(
        map['pressure'] ?? [0.0, 0.0, 0.0, 0.0],
      ),
      bioimpedanceValues: List<double>.from(
        map['bioimpedance'] ?? [0.0, 0.0, 0.0, 0.0],
      ),
      timestamp: DateTime.parse(
        map['timestamp'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  // نسخ الكائن مع تحديث بعض القيم
  SensorData copyWith({
    List<double>? temperatureValues,
    List<double>? pressureValues,
    List<double>? bioimpedanceValues,
    DateTime? timestamp,
  }) {
    return SensorData(
      temperatureValues: temperatureValues ?? this.temperatureValues,
      pressureValues: pressureValues ?? this.pressureValues,
      bioimpedanceValues: bioimpedanceValues ?? this.bioimpedanceValues,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'SensorData(\n'
        '  Temperature: $temperatureValues°C,\n'
        '  Pressure: $pressureValues,\n'
        '  Bioimpedance: $bioimpedanceValues,\n'
        '  Time: $timestamp\n'
        ')';
  }
}

// فئة مساعدة لإدارة تدفق بيانات المستشعرات
class SensorDataManager {
  static final SensorDataManager _instance = SensorDataManager._internal();

  factory SensorDataManager() {
    return _instance;
  }

  SensorDataManager._internal();

  SensorData _currentData = SensorData.defaultValues();
  final List<SensorData> _dataHistory = [];

  // تحديث بيانات المستشعرات الحالية
  void updateSensorData(SensorData newData) {
    _currentData = newData;
    _dataHistory.add(newData);

    // الحفاظ على آخر 100 قراءة فقط
    if (_dataHistory.length > 100) {
      _dataHistory.removeAt(0);
    }
  }

  // الحصول على البيانات الحالية
  SensorData get currentData => _currentData;

  // الحصول على سجل البيانات
  List<SensorData> get dataHistory => List.unmodifiable(_dataHistory);

  // مسح سجل البيانات
  void clearHistory() {
    _dataHistory.clear();
  }

  // تحويل جميع البيانات إلى قائمة خرائط للتخزين
  List<Map<String, dynamic>> exportAllData() {
    return _dataHistory.map((data) => data.toMap()).toList();
  }

  // استيراد البيانات من قائمة خرائط
  void importData(List<Map<String, dynamic>> dataList) {
    _dataHistory.clear();
    for (var dataMap in dataList) {
      _dataHistory.add(SensorData.fromMap(dataMap));
    }
    if (_dataHistory.isNotEmpty) {
      _currentData = _dataHistory.last;
    }
  }
}
