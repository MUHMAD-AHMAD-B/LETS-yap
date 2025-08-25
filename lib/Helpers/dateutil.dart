import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:developer';

class dateUtil {
  // Parse timestamp safely
  static DateTime? _parseTimestamp(String timestamp) {
    try {
      final int ts = int.parse(timestamp);

      // Handle small or invalid timestamps
      if (ts < 1000000000000) {
        log("⚠️ Invalid or small timestamp detected: $timestamp");
        return null; // Return null for invalid timestamps
      }

      // Adjust if timestamp is in microseconds
      final int adjustedTimestamp = ts > 9999999999999 ? ts ~/ 1000 : ts;

      // Convert to local time
      return DateTime.fromMillisecondsSinceEpoch(adjustedTimestamp).toLocal();
    } catch (e) {
      log("❌ Error parsing timestamp: $timestamp, error: $e");
      return null;
    }
  }

  // Get fallback date if timestamp is invalid
  static DateTime _getFallbackDate() {
    return DateTime.now();
  }

  // Format time for chat messages
  static String getFormattedTime(
      {required BuildContext context, required String time}) {
    final date = _parseTimestamp(time) ?? _getFallbackDate();
    return TimeOfDay.fromDateTime(date).format(context);
  }

  // Get message time (for displaying in chat bubbles)
  static String getMessageTime({required String time}) {
    final DateTime sent = _parseTimestamp(time) ?? _getFallbackDate();
    final DateTime now = DateTime.now();

    final String formattedTime = DateFormat('h:mm a').format(sent);

    if (now.day == sent.day &&
        now.month == sent.month &&
        now.year == sent.year) {
      return formattedTime;
    }

    final String formattedDate = now.year == sent.year
        ? '${sent.day} ${_getMonth(sent)}'
        : '${sent.day} ${_getMonth(sent)} ${sent.year}';

    return '$formattedTime - $formattedDate';
  }

  // Get last message time (used in chat user card)
  static String getLastMessageTime(
      {required BuildContext context,
        required String time,
        bool showYear = false}) {
    final DateTime sent = _parseTimestamp(time) ?? _getFallbackDate();
    final DateTime now = DateTime.now();

    if (now.day == sent.day &&
        now.month == sent.month &&
        now.year == sent.year) {
      return TimeOfDay.fromDateTime(sent).format(context);
    }

    return showYear
        ? '${sent.day} ${_getMonth(sent)} ${sent.year}'
        : '${sent.day} ${_getMonth(sent)}';
  }

  // Get formatted last active time of user in chat screen
  static String getLastActiveTime(
      {required BuildContext context, required String lastActive}) {
    final DateTime time = _parseTimestamp(lastActive) ?? _getFallbackDate();
    final DateTime now = DateTime.now();

    String formattedTime = TimeOfDay.fromDateTime(time).format(context);
    if (time.day == now.day &&
        time.month == now.month &&
        time.year == time.year) {
      return 'Last seen today at $formattedTime';
    }

    if ((now.difference(time).inHours / 24).round() == 1) {
      return 'Last seen yesterday at $formattedTime';
    }

    return 'Last seen on ${time.day} ${_getMonth(time)} at $formattedTime';
  }

  // Get month name from month number
  static String _getMonth(DateTime date) {
    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sept', 'Oct', 'Nov', 'Dec'
    ];
    return months[date.month - 1];
  }
  // Get only the date (without time)
  static String getFormattedDate({required String time}) {
    final DateTime date = _parseTimestamp(time) ?? _getFallbackDate();
    return DateFormat('dd MMM yyyy').format(date); // Example: 06 Feb 2025
  }

}
