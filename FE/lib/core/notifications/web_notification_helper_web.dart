// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<bool> requestWebNotificationPermission() async {
  final permission = await html.Notification.requestPermission();
  return permission == 'granted';
}

bool isWebNotificationPermissionGranted() {
  return html.Notification.permission == 'granted';
}

void showWebNotification(String title, String body) {
  if (html.Notification.permission == 'granted') {
    html.Notification(title, body: body);
  }
}
