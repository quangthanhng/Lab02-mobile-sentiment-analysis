import 'dart:convert';
import 'package:http/http.dart' as http;

class SentimentResult {
  final String text;
  final String segmentedText;
  final String sentiment;
  final double confidence;
  final Map<String, double> probabilities;

  SentimentResult({
    required this.text,
    required this.segmentedText,
    required this.sentiment,
    required this.confidence,
    required this.probabilities,
  });

  factory SentimentResult.fromJson(Map<String, dynamic> json) {
    return SentimentResult(
      text: json['text'] ?? '',
      segmentedText: json['segmented_text'] ?? '',
      sentiment: json['sentiment'] ?? '',
      confidence: (json['confidence'] ?? 0).toDouble(),
      probabilities: {
        'NEG': (json['probabilities']?['NEG'] ?? 0).toDouble(),
        'POS': (json['probabilities']?['POS'] ?? 0).toDouble(),
        'NEU': (json['probabilities']?['NEU'] ?? 0).toDouble(),
      },
    );
  }
}

class SentimentService {
  // ⚠️ Đổi IP nếu chạy trên thiết bị thật
  // Android Emulator: 10.0.2.2
  // iOS Simulator / Desktop: localhost hoặc 127.0.0.1
  // Thiết bị thật: IP máy tính trong mạng LAN (ví dụ: 192.168.1.x)
  // Android Emulator: http://10.0.2.2:5001
  // iOS Simulator:    http://127.0.0.1:5001
  static const String baseUrl = 'http://127.0.0.1:5001';

  Future<SentimentResult> analyzeSentiment(String text) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SentimentResult.fromJson(data);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? 'Unknown error');
      }
    } catch (e) {
      throw Exception('Không thể kết nối đến server: $e');
    }
  }
}
