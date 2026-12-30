import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../auth/model/login_model.dart';
import '../../../landlord_flow/inquiries/model/get_landlord_enquiries_model.dart' hide Items;
import '../../../socket_service/socket_service.dart';
import '../../../utils/app_constant.dart';
import '../../inquiry_chat/model/get_all_message_chat_model.dart';

class TenantChatMessage {
  TenantChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timeLabel,
    this.showAvatar = false,
    this.isSystem = false,
  });

  final String id;
  final String text;
  final bool isMe;
  final String timeLabel;
  final bool showAvatar;
  final bool isSystem;
}

class TenantLandlordChatController extends GetxController {
  late  String landlordName;
  late  String propertyTitle;
  late  String address;
  late  String imageAsset;
  late  String avatarAsset;
  late  String checkIn;
  late  String checkOut;
  late  String whichCall;
  // late  bool isOnline;
  late String enquiryId;
  late String listingId;
  late int peerId;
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
  final FocusNode focusNode = FocusNode();

  RxBool showEmoji = false.obs;
  final RxList<TenantChatMessage> messages = <TenantChatMessage>[].obs;
  final RxList<Items> getAllMessages = <Items>[].obs;


  final ImagePicker _picker = ImagePicker();
  final Rx<File?> selectedImage = Rx<File?>(null);   // 👈 NEW — preview ke liye
  RxBool isSending = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    landlordName = args['name'] as String? ?? 'Steve Austin';
    propertyTitle = args['propertyTitle'] as String? ?? 'Modern Room Near 75 Howard Street';
    address = args['address'] as String? ?? '75 Howard St, San Francisco';
    imageAsset = args['imageAsset'] as String? ?? '';
    avatarAsset = args['avatar'] as String? ??
        (imageAsset.isNotEmpty ? imageAsset : ProjectImages.landLordProfile);
    checkIn = args['checkIn'] as String? ?? '24 April 2024';
    checkOut = args['checkOut'] as String? ?? '27 April 2024';
    whichCall = args['whichCall'] as String? ?? '';
    isOnline.value = args['isOnline'] as bool? ?? true;
    enquiryId     = args['enquiryId']?.toString() ?? '';
    listingId     = args['listingId']?.toString() ?? '';
    peerId        = int.tryParse(args['userId']?.toString() ?? '') ?? 0;
    purpose       = args['purpose']?.toString() ?? 'rent';
    salePrice     = double.tryParse(args['salePrice']?.toString() ?? '');
    currency      = args['currency']?.toString() ?? 'USD';
    city          = args['city']?.toString() ?? '';
    state         = args['state']?.toString() ?? '';
    country       = args['country']?.toString() ?? '';
    listingCode   = args['listingCode']?.toString() ?? '';
    final avatarRaw = args['avatar'] as String? ?? '';
    avatarAsset = avatarRaw.isNotEmpty
        ? avatarRaw  // already full URL pass hoti hai TenantMessageListController se
        : '';
    _loadUserAndFetch();

    // _seedMessages();
  }
  RxInt  myUserId= 0.obs;

  Future<void> _loadUserAndFetch() async {
    // 1. User ID load karo
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user');
    if (userString != null) {
      final user = User.fromJson(jsonDecode(userString) as Map<String, dynamic>);
      myUserId.value = user.id ?? 0;
    }

    // 2. Socket room join
    final id = int.tryParse(enquiryId);
    if (id != null) {
      SocketService.to.joinEnquiry(id);
      print('🚪 Tenant joined enquiry room: $id');
    }

    // 3. API se history fetch
    await fetchMessages();

    // 4. Socket real-time listen
    _listenSocket();
    _listenUserStatus();
  }

  // ─── Socket listener ──────────────────────────────────────────────────────
  void _listenSocket() {
    SocketService.to.listenNewMessage((data) {
      print('💬 Tenant new_message: $data');
      try {
        final map = data is Map<String, dynamic>
            ? data
            : Map<String, dynamic>.from(data as Map);

        final newItem = Items.fromJson(map);

        // Same ID already hai to skip
        final alreadyExists = getAllMessages.any((m) => m.id == newItem.id);
        if (alreadyExists) return;

        // Apna optimistic message temp ID (bada number) se match karke replace karo
        final isDuplicate = getAllMessages.any(
              (m) =>
          m.senderId == newItem.senderId &&
              m.content == newItem.content &&
              m.id != null &&
              m.id! > 1000000000000,
        );

        if (isDuplicate) {
          final idx = getAllMessages.indexWhere(
                (m) =>
            m.senderId == newItem.senderId &&
                m.content == newItem.content &&
                m.id! > 1000000000000,
          );
          if (idx != -1) getAllMessages[idx] = newItem;
          return;
        }

        getAllMessages.add(newItem);
        _scrollToEnd();
      } catch (e) {
        print('Tenant socket parse error: $e');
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



  RxBool isLoading = false.obs;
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
      print('Tenant fetchMessages uri: $uri');

      final response = await http.get(uri, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      });

      print('Tenant fetchMessages status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final chatResponse = GetAllMessageChatModel.fromJson(body);
        if (chatResponse.success == true) {
          enquiryStatus.value =
              (chatResponse.data?.status ?? 'open').toLowerCase();
          final items = chatResponse.data?.items ?? [];
          // API latest-first → reverse for oldest-first display
          getAllMessages.assignAll(items.reversed.toList());
          _scrollToEnd();
        }
      }
    } catch (e) {
      print('Tenant fetchMessages error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ─── POST /enquiries/{enquiryId}/messages ─────────────────────────────────

  // ─── UPDATED: sendMessage — ab image ke sath bhi kaam karega ────
// ─── NEW: Sirf image bhejne ke liye dedicated method ────────────
  Future<void> sendImageMessage(File imageFile) async {
    isSending.value = true;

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

      // 👇 FIX — mime type detect karke explicitly set karo
      final mimeTypeStr = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      final mimeSplit = mimeTypeStr.split('/');

      request.files.add(
        await http.MultipartFile.fromPath(
          'chat_attachment',
          imageFile.path,
          contentType: MediaType(mimeSplit[0], mimeSplit[1]),   // 👈 ye missing tha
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
        final attachmentUrl = data?['attachmentUrl']?.toString();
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

  /* Future<void> sendImageMessage(File imageFile) async {
    isSending.value = true;

    // Optimistic UI — local file path se turant dikhao
    final tempItem = Items(
      id: DateTime.now().millisecondsSinceEpoch,
      enquiryId: int.tryParse(enquiryId),
      senderId: myUserId.value,
      content: '',
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
      attachment: imageFile.path,   // local path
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
      request.files.add(
        await http.MultipartFile.fromPath('chat_attachment', imageFile.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('sendImageMessage status: ${response.statusCode}');
      print('sendImageMessage body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'];
        final newId = data?['id'] as int?;
        final attachmentUrl = data?['attachmentUrl']?.toString(); // apni API ke response key se match karo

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
              attachment: attachmentUrl?.isNotEmpty == true
                  ? AppConstant.imageUrl + attachmentUrl!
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
  }*/

  // ─── Text sendMessage — same rahega (koi image logic yahan nahi) ──
  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    final tempItem = Items(
      id: DateTime.now().millisecondsSinceEpoch,
      enquiryId: int.tryParse(enquiryId),
      senderId: myUserId.value,
      content: text,
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
    );
    getAllMessages.add(tempItem);
    messageController.clear();
    showEmoji.value = false;
    _scrollToEnd();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final uri = Uri.parse('${AppConstant.baseUrl}enquiries/$enquiryId/messages');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'enquiryId': enquiryId, 'content': text}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final newId = body['data']?['id'] as int?;
        if (newId != null) {
          final idx = getAllMessages.indexWhere((m) => m.id == tempItem.id);
          if (idx != -1) {
            getAllMessages[idx] = Items(
              id: newId,
              enquiryId: tempItem.enquiryId,
              senderId: tempItem.senderId,
              content: tempItem.content,
              isRead: tempItem.isRead,
              createdAt: tempItem.createdAt,
            );
          }
        }
      } else {
        getAllMessages.removeWhere((m) => m.id == tempItem.id);
      }
    } catch (e) {
      getAllMessages.removeWhere((m) => m.id == tempItem.id);
      print('sendMessage error: $e');
    }
  }

  // Future<void> sendMessage() async {
  //   final text = messageController.text.trim();
  //   if (text.isEmpty) return;
  //
  //   // Optimistic UI
  //   final tempItem = Items(
  //     id: DateTime.now().millisecondsSinceEpoch,
  //     enquiryId: int.tryParse(enquiryId),
  //     senderId: myUserId.value,
  //     content: text,
  //     isRead: false,
  //     createdAt: DateTime.now().toIso8601String(),
  //   );
  //   getAllMessages.add(tempItem);
  //   messageController.clear();
  //   showEmoji.value = false;
  //   _scrollToEnd();
  //
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final token = prefs.getString('token') ?? '';
  //
  //     final uri = Uri.parse(
  //       '${AppConstant.baseUrl}enquiries/$enquiryId/messages',
  //     );
  //
  //     final response = await http.post(
  //       uri,
  //       headers: {
  //         'Content-Type': 'application/json',
  //         'Authorization': 'Bearer $token',
  //       },
  //       body: jsonEncode({
  //         'enquiryId': enquiryId,
  //         'content': text,
  //       }),
  //     );
  //
  //     print('Tenant sendMessage status: ${response.statusCode}');
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       // Socket ka new_message event aayega jo replace karega
  //       // Fallback: response se ID le kar replace karo
  //       final body = jsonDecode(response.body);
  //       final newId = body['data']?['id'] as int?;
  //       if (newId != null) {
  //         final idx = getAllMessages.indexWhere((m) => m.id == tempItem.id);
  //         if (idx != -1) {
  //           getAllMessages[idx] = Items(
  //             id: newId,
  //             enquiryId: tempItem.enquiryId,
  //             senderId: tempItem.senderId,
  //             content: tempItem.content,
  //             isRead: tempItem.isRead,
  //             createdAt: tempItem.createdAt,
  //           );
  //         }
  //       }
  //     } else {
  //       getAllMessages.removeWhere((m) => m.id == tempItem.id);
  //     }
  //   } catch (e) {
  //     getAllMessages.removeWhere((m) => m.id == tempItem.id);
  //     print('Tenant sendMessage error: $e');
  //   }
  // }


  // ─── Camera se image lo aur turant bhejo ────────────────────────
  Future<void> pickFromCamera() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (picked != null) {
      await sendImageMessage(File(picked.path));   // 👈 pick hote hi send
    }
  }

  // ─── Gallery se image lo aur turant bhejo ───────────────────────
  Future<void> pickFromGallery() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      await sendImageMessage(File(picked.path));   // 👈 pick hote hi send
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

  void removeSelectedImage() {
    selectedImage.value = null;
  }


  String formatTime(String? isoString) {
    final t = DateTime.tryParse(isoString ?? '') ?? DateTime.now();
    var h = t.hour;
    final am = h >= 12 ? 'PM' : 'AM';
    if (h == 0) h = 12;
    else if (h > 12) h -= 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m $am';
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

  @override
  void onClose() {
    // Room leave + listener off
    final id = int.tryParse(enquiryId);
    if (id != null) {
      SocketService.to.leaveEnquiry(id);
      print('👋 Tenant left enquiry room: $id');
    }
    SocketService.to.stopListeningNewMessage();
    SocketService.to.stopListeningUserStatus();
    messageController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    super.onClose();
  }

  void _seedMessages() {
    // messages.assignAll([
    //   TenantChatMessage(
    //     id: 'sys',
    //     text: 'Booking confirmed! You can now chat with the\nLandlord.',
    //     isMe: false,
    //     timeLabel: '',
    //     isSystem: true,
    //   ),
    //   TenantChatMessage(
    //     id: '1',
    //     text: 'Hi! Thanks for booking. When would you like to schedule a move-in visit?',
    //     isMe: false,
    //     timeLabel: '10:30 AM',
    //     showAvatar: true,
    //   ),
    //   TenantChatMessage(
    //     id: '2',
    //     text: 'Hi Steve, I am available this weekend. Does Saturday work for you?',
    //     isMe: true,
    //     timeLabel: '10:32 AM',
    //   ),
    //   TenantChatMessage(
    //     id: '3',
    //     text: 'Saturday works perfectly. I will send you the exact time shortly.',
    //     isMe: false,
    //     timeLabel: '10:35 AM',
    //     showAvatar: true,
    //   ),
    // ]);
  }



  void sendMessageStatic() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;
    messages.add(
      TenantChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isMe: true,
        timeLabel: _formatTime(DateTime.now()),
      ),
    );
    messageController.clear();
    _scrollToEnd();
  }

  // void _scrollToEnd() {
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (scrollController.hasClients) {
  //       scrollController.animateTo(
  //         scrollController.position.maxScrollExtent,
  //         duration: const Duration(milliseconds: 250),
  //         curve: Curves.easeOut,
  //       );
  //     }
  //   });
  // }

  String _formatTime(DateTime t) {
    final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  // @override
  // void onClose() {
  //   messageController.dispose();
  //   scrollController.dispose();
  //   super.onClose();
  // }
}
