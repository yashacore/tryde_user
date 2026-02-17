import 'dart:convert';
import 'package:http/http.dart' as http;

class KafkaEventService {
  static const String _baseUrl = "api.tryde.in:29092";

  static Future<void> sendEvent({
    required String topic,
    required Map<String, dynamic> data,
  }) async {
    final response = await http.post(
      Uri.parse("$_baseUrl/kafka/publish"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "topic": topic,
        "payload": data,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to send Kafka event");
    }
  }
}
