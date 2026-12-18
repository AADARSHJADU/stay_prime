import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_constant.dart';
import '../model/get_notification_model.dart';

class NotificationController extends GetxController {
  final RxList<GetNotificationListDataModel> notifications =
      <GetNotificationListDataModel>[].obs;

  final RxBool isLoading = false.obs;       // first load
  final RxBool isLoadingMore = false.obs;   // pagination load
  final RxBool hasNextPage = true.obs;
  final RxString errorMessage = ''.obs;

  int _currentPage = 1;
  static const int _pageSize = 10;

  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    fetchNotifications(isRefresh: true);
    scrollController.addListener(_onScroll);
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;

    // 200px before the end, trigger next page load
    if (currentScroll >= maxScroll - 200) {
      loadMore();
    }
  }

  Future<void> fetchNotifications({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      hasNextPage.value = true;
      errorMessage.value = '';
    }

    try {
      isLoading.value = true;
      final result = await _fetchPage(_currentPage);

      if (result != null) {
        notifications.assignAll(result.items ?? []);
        hasNextPage.value = result.pagination?.hasNextPage ?? false;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || isLoading.value || !hasNextPage.value) return;

    try {
      isLoadingMore.value = true;
      final nextPage = _currentPage + 1;
      final result = await _fetchPage(nextPage);

      if (result != null) {
        notifications.addAll(result.items ?? []);
        _currentPage = nextPage;
        hasNextPage.value = result.pagination?.hasNextPage ?? false;
      }
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<Data?> _fetchPage(int page) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        errorMessage.value = 'Session expired, please login again';
        debugPrint('Token not found');
        return null;
      }

      final String url =
          '${AppConstant.baseUrl}${AppConstant.getNotification}?page=$page&limit=$_pageSize';

      debugPrint('getNotification URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('getNotification status: ${response.statusCode}');
      debugPrint('getNotification body: ${response.body}');

      if (response.statusCode == 200) {
        final model = GetNotificationListModel.fromJson(jsonDecode(response.body));
        return model.data;
      } else {
        final decoded = jsonDecode(response.body);
        errorMessage.value = decoded['message'] ?? 'Failed to load notifications';
        debugPrint('getNotification Error: ${decoded['message']}');
        return null;
      }
    } catch (e) {
      errorMessage.value = 'Something went wrong';
      debugPrint('Error getNotification: $e');
      return null;
    }
  }

  Future<bool> deleteNotification(int id) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        debugPrint('Token not found');
        Get.snackbar('Error', 'Session expired, please login again',
            snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      final String url = '${AppConstant.baseUrl}${AppConstant.getNotification}/$id';
      debugPrint('deleteNotification URL: $url');

      final response = await http.delete(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint('deleteNotification status: ${response.statusCode}');
      debugPrint('deleteNotification body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        Get.snackbar('Error', decoded['message'] ?? 'Failed to delete notification',
            snackPosition: SnackPosition.BOTTOM);
        return false;
      }
    } catch (e) {
      debugPrint('Error deleteNotification: $e');
      Get.snackbar('Error', 'Something went wrong', snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  /// Optimistic remove: UI se turant hata do, API fail ho to wapas add kar do
  Future<void> removeNotification(GetNotificationListDataModel item) async {
    final index = notifications.indexOf(item);
    if (index == -1) return;

    // optimistic UI update
    notifications.removeAt(index);

    final success = await deleteNotification(item.id ?? 0);

    if (!success) {
      // rollback agar API fail ho gayi
      notifications.insert(index, item);
    }
  }

  Future<void> refresh() => fetchNotifications(isRefresh: true);

  // ---- Helpers for UI ----
  IconData iconForType(String? type) {
    switch (type) {
      case 'enquiry':
        return Icons.chat_bubble_outline;
      case 'booking':
        return Icons.event_available_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  Color colorForType(String? type) {
    switch (type) {
      case 'enquiry':
        return const Color(0xff2E7DFF);
      case 'booking':
        return const Color(0xff1C9A56);
      default:
        return const Color(0xff9CA3AF);
    }
  }

  String timeAgo(String? createdAt) {
    if (createdAt == null) return '';
    final date = DateTime.tryParse(createdAt);
    if (date == null) return '';

    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}