import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;

class NotificationService {
  final String botToken = "8775990840:AAFDLSzSqskuek5B4j4JtoItJIW1VQGco9w";
  final String chatId = "-1003904517525";

  Future<void> sendTelegramMessage(String message) async {
    final url = Uri.parse("https://api.telegram.org/bot$botToken/sendMessage");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "chat_id": chatId,
          "text": message,
          "parse_mode": "Markdown",
        }),
      );
      if (response.statusCode != 200) {
        developer.log("Telegram error: ${response.body}", name: 'NOTIFICATION');
      }
    } catch (e) {
      developer.log("Failed to send Telegram message: $e", name: 'NOTIFICATION');
    }
  }
}
