import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:stay_prime/utils/app_constant.dart';

class SocketService extends GetxService {
  static SocketService get to => Get.find();

  IO.Socket? socket;

  bool get isConnected => socket?.connected ?? false;

  Future<void> connect(String token) async {
    if (socket != null && socket!.connected) {
      return;
    }
      debugPrint('websocket token====$token');

    socket = IO.io(
      AppConstant.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({
        'token': 'Bearer $token',
      })
          .build(),
    );

    socket!.connect();

    socket!.onConnect((_) {
      debugPrint('✅ Socket Connected');
      debugPrint('Socket ID : ${socket!.id}');
      debugPrint('Socket connected : ${socket!.connected}');
    });

    socket!.onDisconnect((_) {
      debugPrint('❌ Socket Disconnected');
    });

    socket!.onConnectError((error) {
      debugPrint('❌ Connect Error : $error');
    });

    socket!.onError((error) {
      debugPrint('❌ Socket Error : $error');
    });
  }

  void disconnect() {
    socket?.disconnect();
    socket?.dispose();
  }

  void joinEnquiry(int enquiryId) {
    socket?.emit(
      'join_enquiry',
      {
        'enquiryId': enquiryId,
      },
    );

    debugPrint('Joined enquiry: $enquiryId');
  }

  void leaveEnquiry(int enquiryId) {
    socket?.emit(
      'leave_enquiry',
      {
        'enquiryId': enquiryId,
      },
    );

    debugPrint('Left enquiry: $enquiryId');
  }

  void listenNewMessage(Function(dynamic) callback) {
    socket?.on('new_message', callback);
  }

  void stopListeningNewMessage() {
    socket?.off('new_message');
  }

  void listenNewEnquiry(Function(dynamic) callback) {
    socket?.on('new_enquiry', callback);
  }
  // ─── NEW: User online/offline status ──────────────────────────────
  void listenUserStatus(Function(dynamic) callback) {
    socket?.on('user_status', callback);
  }

  void stopListeningUserStatus() {
    socket?.off('user_status');
  }
}