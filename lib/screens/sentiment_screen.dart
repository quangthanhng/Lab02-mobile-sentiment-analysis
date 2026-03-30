import 'package:flutter/material.dart';
import '../services/sentiment_service.dart';

class SentimentScreen extends StatefulWidget {
  const SentimentScreen({super.key});

  @override
  State<SentimentScreen> createState() => _SentimentScreenState();
}

class _SentimentScreenState extends State<SentimentScreen> {
  final TextEditingController _textController = TextEditingController();
  final SentimentService _service = SentimentService();

  SentimentResult? _result;
  bool _isLoading = false;
  String? _errorMessage;

  // Lấy màu nền theo sentiment (giống hình mẫu)
  Color _getBackgroundColor() {
    if (_result == null) return Colors.white;
    switch (_result!.sentiment) {
      case 'POS':
        return Colors.green; // Tích cực → Xanh lá
      case 'NEG':
        return Colors.red.shade800; // Tiêu cực → Đỏ đậm
      case 'NEU':
        return Colors.blue.shade300; // Trung tính → Xanh dương nhạt
      default:
        return Colors.white;
    }
  }

  // Lấy emoji theo sentiment (giống hình mẫu)
  String _getEmoji() {
    if (_result == null) return '🤔';
    switch (_result!.sentiment) {
      case 'POS':
        return '😃'; // Vui vẻ
      case 'NEG':
        return '☹️'; // Buồn
      case 'NEU':
        return '😐'; // Trung tính
      default:
        return '🤔';
    }
  }

  // Lấy label tiếng Việt
  String _getSentimentLabel() {
    if (_result == null) return '';
    switch (_result!.sentiment) {
      case 'POS':
        return 'Tích cực (Positive)';
      case 'NEG':
        return 'Tiêu cực (Negative)';
      case 'NEU':
        return 'Trung tính (Neutral)';
      default:
        return '';
    }
  }

  Future<void> _analyzeSentiment() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _errorMessage = 'Vui lòng nhập văn bản cần phân tích';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final result = await _service.analyzeSentiment(text);
      setState(() {
        _result = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sentiment'),
        centerTitle: true,
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: _getBackgroundColor(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // ===== Ô nhập văn bản =====
                TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: 'Nhập văn bản tiếng Việt...',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // ===== Nút Submit =====
                SizedBox(
                  width: 200,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _analyzeSentiment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.grey),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Submit',
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 30),

                // ===== Hiển thị Emoji =====
                if (_result != null)
                  Text(
                    _getEmoji(),
                    style: const TextStyle(fontSize: 80),
                  ),

                // ===== Hiển thị Label =====
                if (_result != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _getSentimentLabel(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Độ tin cậy: ${(_result!.confidence * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],

                // ===== Chi tiết xác suất =====
                if (_result != null) ...[
                  const SizedBox(height: 20),
                  _buildProbabilityBar(
                      'Tích cực (POS)',
                      _result!.probabilities['POS']!,
                      Colors.green),
                  _buildProbabilityBar(
                      'Tiêu cực (NEG)',
                      _result!.probabilities['NEG']!,
                      Colors.red),
                  _buildProbabilityBar(
                      'Trung tính (NEU)',
                      _result!.probabilities['NEU']!,
                      Colors.blue),
                ],

                // ===== Văn bản đã tách từ =====
                if (_result != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Văn bản đã tách từ:',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _result!.segmentedText,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // ===== Hiển thị lỗi =====
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade800),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget thanh tiến trình xác suất
  Widget _buildProbabilityBar(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 16,
                backgroundColor: Colors.white30,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(value * 100).toStringAsFixed(1)}%',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
