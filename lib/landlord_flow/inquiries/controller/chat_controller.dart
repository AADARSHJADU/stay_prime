import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/bottom_chat/controller/tenant_message_list_controller.dart';

import '../../../auth/model/login_model.dart';
import '../../../socket_service/socket_service.dart';
import '../../../tenant_flow/chat/controller/tenant_landlord_chat_controller.dart';
import '../../../tenant_flow/inquiry_chat/model/get_all_message_chat_model.dart';
import '../../../utils/app_constant.dart';
import '../../dashboard/screen/main_shell_screen.dart';

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timeLabel,
    required this.showAvatar,
  });

  final String id;
  final String text;
  final bool isMe;
  final String timeLabel;
  final bool showAvatar;
}

class ChatController extends GetxController {
  late  String peerName;
  late  String image;
  late  String enquiryId;
  // late  bool isOnline;
  late int peerId;              // 👈 NEW — peer ka userId (interlocutor.id)
  late String listingId;
  late String propertyTitle;
  late String address;
  late String imageAsset;
  late String purpose;
  double? salePrice;
  late String currency;
  late String city;
  late String state;
  late String country;
  late String listingCode;

  final RxBool isOnline = false.obs;
  final RxString enquiryStatus = 'open'.obs;
  bool get isEnquiryClosed =>
      enquiryStatus.value == 'closed' || enquiryStatus.value == 'resolved';
  final messageController = TextEditingController();
  final scrollController = ScrollController();

  final RxList<ChatMessage> messages = <ChatMessage>[].obs;

  RxInt  myUserId= 0.obs;
  final RxList<Items> getAllMessages = <Items>[].obs;

  RxBool isLoading = false.obs;

  final ImagePicker _picker = ImagePicker();
  RxBool isSending = false.obs;


  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is Map) {
      image = args['image']?.toString() ?? '';
      peerName = args['name']?.toString() ?? '';
      isOnline.value = args['isOnline'] ?? false;
      enquiryId = args['enquiryId']?.toString() ?? '';
      peerId = int.tryParse(args['userId']?.toString() ?? '') ?? 0;
      listingId = args['listingId']?.toString() ?? '';
      propertyTitle = args['propertyTitle']?.toString() ?? '';
      address = args['address']?.toString() ?? '';
      imageAsset = args['imageAsset']?.toString() ?? '';
      purpose = args['purpose']?.toString() ?? 'rent';
      salePrice = double.tryParse(args['salePrice']?.toString() ?? '');
      currency = args['currency']?.toString() ?? 'USD';
      city = args['city']?.toString() ?? '';
      state = args['state']?.toString() ?? '';
      country = args['country']?.toString() ?? '';
      listingCode = args['listingCode']?.toString() ?? '';
    } else {
      image = '';
      peerName = '';
      enquiryId = '';
      peerId = 0;
      listingId = '';
      propertyTitle = '';
      address = '';
      imageAsset = '';
      purpose = 'rent';
      currency = 'USD';
      city = '';
      state = '';
      country = '';
      listingCode = '';
    }
    _loadUserAndFetch();
    // _seedMessages();
  }

  String formatTime(String? isoString) {
    final t = DateTime.tryParse(isoString ?? '') ?? DateTime.now();
    var h = t.hour;
    final am = h >= 12 ? 'PM' : 'AM';
    if (h == 0) {
      h = 12;
    } else if (h > 12) {
      h -= 12;
    }
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m $am';
  }

  Future<void> _loadUserAndFetch() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');
    if (userString != null) {
      final userMap = jsonDecode(userString) as Map<String, dynamic>;
      final user = User.fromJson(userMap);
      myUserId.value = user.id ?? 0;
    }

    // 2. Socket room join karo
    final id = int.tryParse(enquiryId);
    if (id != null) {
      SocketService.to.joinEnquiry(id);
      print('🚪 Joined enquiry room: $id');
    }

    // 3. API se history fetch karo
    await fetchMessages();

    // 4. Socket se real-time new messages suno
    _listenSocket();
    _listenUserStatus();
  }

  // ─── Socket listener ───────────────────────────────────────────────────────
  void _listenSocket() {
    SocketService.to.listenNewMessage((data) {
      print('💬 new_message received: $data');


      try {
        final map = data is Map<String, dynamic>
            ? data
            : Map<String, dynamic>.from(data as Map);
        final newItem = Items.fromJson(map);

        // Duplicate check — same ID already list mein hai to skip
        final alreadyExists = getAllMessages.any((m) => m.id == newItem.id);
        if (alreadyExists) return;


        final isDuplicate = getAllMessages.any(
              (m) =>
          m.senderId == newItem.senderId &&
              m.content == newItem.content &&
              m.id != null &&
              m.id! > 1000000000000, // temp ID (milliseconds) hota hai bada
        );

        if (isDuplicate) {
          // Temp item ko real item se replace karo
          final idx = getAllMessages.indexWhere(
                (m) =>
            m.senderId == newItem.senderId &&
                m.content == newItem.content &&
                m.id! > 1000000000000,
          );
          if (idx != -1) {
            getAllMessages[idx] = newItem;
          }
          return;
        }

        getAllMessages.add(newItem);
        _scrollToEnd();
      } catch (e, s) {
        print('Socket message parse error: $e');
        print(s);
      }
    });
  }

  // ─── NEW: live online/offline status listener ─────────────────────
  void _listenUserStatus() {
    SocketService.to.listenUserStatus((data) {
      print('👤 User Status Update: $data');
      try {
        final map = data is Map<String, dynamic>
            ? data
            : Map<String, dynamic>.from(data as Map);

        final updatedUserId = map['userId'] is int
            ? map['userId'] as int
            : int.tryParse(map['userId'].toString());

        if (updatedUserId == null || updatedUserId != peerId) return;

        final status = map['status']?.toString().toLowerCase();
        print('status: $status');

        isOnline.value = status == 'online';
        print(' isOnline.value: ${ isOnline.value}');
        // agar lastSeen dikhana ho to yahan store kar sakte ho
        // final lastSeen = map['lastSeen']?.toString();
      } catch (e) {
        print('user_status parse error: $e');
      }
    });
  }


  // ─── GET /enquiries/{enquiryId}/messages ──────────────────────────────────
  Future<void> fetchMessages({int page = 1, int limit = 20}) async {
    if (enquiryId.isEmpty) return;
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final uri = Uri.parse(
        '${AppConstant.baseUrl}enquiries/$enquiryId/messages?page=$page&limit=$limit',
      );
      print('ChatController fetchMessages uri: $uri');

      final response = await http.get(uri, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      });

      print('status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final chatResponse = GetAllMessageChatModel.fromJson(body);

        if (chatResponse.success == true) {
          enquiryStatus.value =
              (chatResponse.data?.status ?? 'open').toLowerCase();
          final items = chatResponse.data?.items ?? [];
          // API latest-first deta hai → reverse for oldest-first display
          getAllMessages.assignAll(items.reversed.toList());
          _scrollToEnd();
        }
      }
    } catch (e) {
      print('fetchMessages error: $e');
    } finally {
      isLoading.value = false;
    }
  }


  // ─── SEND message ─────────────────────────────────────────────────────────
  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    // Optimistic UI — Items object bana ke add karo
    final tempItem = Items(
      id: DateTime.now().millisecondsSinceEpoch,
      enquiryId: int.parse(enquiryId),
      senderId: myUserId.value,
      content: text,
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
    );
    getAllMessages.add(tempItem);
    messageController.clear();
    _scrollToEnd();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final uri = Uri.parse(
        '${AppConstant.baseUrl}enquiries/$enquiryId/messages',
      );

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'enquiryId': enquiryId,
          'content': text,
        }),
      );

      print('sendMessage token: $token');
      print('sendMessage uri: $uri');
      print('sendMessage body: ${response.body}');
      print('sendMessage status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        // Server se aaye real ID se temp replace karo (optional)
        final newId = body['data']?['id'];
        if (newId != null) {
          final idx = messages.indexWhere((m) => m.id == tempItem.id);
          if (idx != -1) {
            getAllMessages[idx] = Items(
              id: newId as int,
              enquiryId: tempItem.enquiryId,
              senderId: tempItem.senderId,
              content: tempItem.content,
              isRead: tempItem.isRead,
              createdAt: tempItem.createdAt,
            );
          }
        }
      } else {
        // fail hone par temp remove karo
        getAllMessages.removeWhere((m) => m.id == tempItem.id);
      }
    } catch (e) {
      getAllMessages.removeWhere((m) => m.id == tempItem.id);
      print('sendMessage error: $e');
    }
  }


  // ─── NEW: Camera se image lo aur turant bhejo ────────────────────
  Future<void> pickFromCamera() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (picked != null) {
      await sendImageMessage(File(picked.path));
    }
  }

  // ─── NEW: Gallery se image lo aur turant bhejo ───────────────────
  Future<void> pickFromGallery() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      await sendImageMessage(File(picked.path));
    }
  }

  Future<void> pickDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'webp'],
    );
    final path = result?.files.single.path;
    if (path != null && path.isNotEmpty) {
      await sendImageMessage(File(path));
    }
  }


  // ─── NEW: Image message bhejne ka method ─────────────────────────
  Future<void> sendImageMessage(File imageFile) async {
    isSending.value = true;

    // Optimistic UI — local path se turant dikhao
    final tempItem = Items(
      id: DateTime.now().millisecondsSinceEpoch,
      enquiryId: int.tryParse(enquiryId),
      senderId: myUserId.value,
      content: '',
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
      attachment: imageFile.path,
    );
    getAllMessages.add(tempItem);
    _scrollToEnd();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final uri = Uri.parse(
        '${AppConstant.baseUrl}enquiries/$enquiryId/messages',
      );

      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });
      request.fields['enquiryId'] = enquiryId;
      request.fields['content'] = '';

      final mimeTypeStr = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final mimeSplit = mimeTypeStr.split('/');

      request.files.add(
        await http.MultipartFile.fromPath(
          'chat_attachment',   // 👈 API field name
          imageFile.path,
          contentType: http.MediaType(mimeSplit[0], mimeSplit[1]),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('sendImageMessage status: ${response.statusCode}');
      print('sendImageMessage body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'];
        final newId = data?['id'] as int?;
        final attachmentUrl = data?['attachmentUrl']?.toString();   // 👈 response key
        final attachmentType = data?['attachmentType']?.toString();

        if (newId != null) {
          final idx = getAllMessages.indexWhere((m) => m.id == tempItem.id);
          if (idx != -1) {
            getAllMessages[idx] = Items(
              id: newId,
              enquiryId: tempItem.enquiryId,
              senderId: tempItem.senderId,
              content: '',
              isRead: tempItem.isRead,
              createdAt: tempItem.createdAt,
              attachmentUrl: attachmentUrl,
              attachmentType: attachmentType,
              attachment: attachmentUrl?.isNotEmpty == true
                  ? null
                  : tempItem.attachment,
            );
          }
        }
      } else {
        getAllMessages.removeWhere((m) => m.id == tempItem.id);
      }
    } catch (e) {
      getAllMessages.removeWhere((m) => m.id == tempItem.id);
      print('sendImageMessage error: $e');
    } finally {
      isSending.value = false;
    }
  }




  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // @override
  // void onInit() {
  //   super.onInit();
  //   final args = Get.arguments;
  //   if (args is Map) {
  //
  //
  //     peerName = (args['name'] as String?)?.trim().isNotEmpty == true
  //         ? args['name'] as String
  //         : 'Tim David';
  //     isOnline = args['isOnline'] as bool? ?? true;
  //   } else {
  //     peerName = 'Tim David';
  //     isOnline = true;
  //   }
  //   _seedMessages();
  // }

  void _seedMessages() {
    messages.assignAll([
      ChatMessage(
        id: '1',
        text: 'Hi, I am interested in this property. Is it still available?',
        isMe: false,
        timeLabel: '10:30 AM',
        showAvatar: true,
      ),
      ChatMessage(
        id: '2',
        text: 'Hi Tim, yes it is still available. would you like to schedule a visit?',
        isMe: true,
        timeLabel: '10:30 AM',
        showAvatar: false,
      ),
    ]);
  }

  void sendMessageStatic() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final label = _formatTime(DateTime.now());

    messages.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isMe: true,
        timeLabel: label,
        showAvatar: false,
      ),
    );
    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void onAttach() {
    Get.snackbar('Attachment', 'Pick file — wire picker here', snackPosition: SnackPosition.BOTTOM);
  }

  void onCall() {
    Get.snackbar('Call', 'Start voice call', snackPosition: SnackPosition.BOTTOM);
  }

  void onVideo() {
    Get.snackbar('Video', 'Start video call', snackPosition: SnackPosition.BOTTOM);
  }

  void onMore() {
    Get.snackbar('More', 'Menu — add actions here', snackPosition: SnackPosition.BOTTOM);
  }

  String _formatTime(DateTime t) {
    var h = t.hour;
    final am = h >= 12 ? 'PM' : 'AM';
    if (h == 0) {
      h = 12;
    } else if (h > 12) {
      h -= 12;
    }
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m $am';
  }

  Future<void> updateEnquiryStatus({
    required int enquiryId,
    required String status,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await http.patch(
        Uri.parse(
          "${AppConstant.baseUrl}enquiries/$enquiryId/status",
        ),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "status": status,
        }),
      );

      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response: ${response.body}");

      if (response.statusCode == 200) {
        Get.offAll(() => MainShellScreen());
        Get.snackbar(
          "Success",
          "Conversation status updated successfully.",
        );
      } else {
        final body = jsonDecode(response.body);
        debugPrint("Error chat status: ${body["message"]}");
        // Get.snackbar(
        //   "Error",
        //   body["message"] ?? "Something went wrong",
        // );
      }
    } catch (e) {
      debugPrint("Error chat status: ${e.toString()}");
      // Get.snackbar("Error", e.toString());
    }
  }

  @override
  void onClose() {
    SocketService.to.stopListeningUserStatus();
    messageController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
