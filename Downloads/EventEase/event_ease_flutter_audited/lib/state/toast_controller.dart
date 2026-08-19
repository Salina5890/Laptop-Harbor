import 'package:get/get.dart';

enum ToastType { success, error, info }

class ToastMessage {
  final String id;
  final ToastType type;
  final String title;
  final String? message;
  ToastMessage({required this.id, required this.type, required this.title, this.message});
}

class ToastController extends GetxController {
  final toasts = <ToastMessage>[].obs;
  int _seq = 0;

  void showToast(String title, [String? message, ToastType type = ToastType.info, int durationMs = 3500]) {
    final id = 'toast_${DateTime.now().millisecondsSinceEpoch}_${_seq++}';
    final toast = ToastMessage(id: id, type: type, title: title, message: message);
    toasts.add(toast);

    if (durationMs > 0) {
      Future.delayed(Duration(milliseconds: durationMs), () {
        toasts.removeWhere((t) => t.id == id);
      });
    }
  }

  void success(String title, [String? message]) => showToast(title, message, ToastType.success);
  void error(String title, [String? message]) => showToast(title, message, ToastType.error, 4500);
  void info(String title, [String? message]) => showToast(title, message, ToastType.info);

  void removeToast(String id) => toasts.removeWhere((t) => t.id == id);
}
