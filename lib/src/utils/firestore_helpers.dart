import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

DateTime readDateTime(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  return DateTime.now();
}

List<String> readStringList(dynamic value) {
  if (value is List) {
    return value
        .map((item) => item.toString())
        .where((item) => item.isNotEmpty)
        .toList();
  }
  return const [];
}

String buildPreview(String body) {
  final collapsed = body.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (collapsed.isEmpty) {
    return 'No preview available';
  }
  if (collapsed.length <= 100) {
    return collapsed;
  }
  return '${collapsed.substring(0, 97)}...';
}

String formatMessageDate(DateTime value) {
  final now = DateTime.now();
  final local = value.toLocal();
  final sameDay =
      now.year == local.year &&
      now.month == local.month &&
      now.day == local.day;
  if (sameDay) {
    return DateFormat('h:mm a').format(local);
  }
  if (now.year == local.year) {
    return DateFormat('MMM d').format(local);
  }
  return DateFormat('MM/dd/yy').format(local);
}

String formatDetailDate(DateTime value) {
  return DateFormat('MMM d, y • h:mm a').format(value.toLocal());
}

String initialsFor(String value) {
  final pieces = value
      .trim()
      .split(RegExp(r'\s+'))
      .where((item) => item.isNotEmpty)
      .toList();
  if (pieces.isEmpty) {
    return '?';
  }
  if (pieces.length == 1) {
    return pieces.first.substring(0, 1).toUpperCase();
  }
  return '${pieces.first[0]}${pieces.last[0]}'.toUpperCase();
}
