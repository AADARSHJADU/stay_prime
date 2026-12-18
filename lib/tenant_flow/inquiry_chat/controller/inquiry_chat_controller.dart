import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/utils/app_constant.dart';

import '../../../auth/model/login_model.dart';
import '../../../utils/images.dart';
import '../model/enquiry_created_model.dart';
import '../model/get_all_message_chat_model.dart';

class InquiryChatController extends GetxController {
  late String landlordName;
  late String propertyTitle;
  late String address;
  late String imageAsset;
  late String avatarAsset;
  late String checkIn;
  late String checkOut;
  late String whichCall;
  late bool isOnline;
  late String listingId; // listing ka ID args se aayega

  int? enquiryId; // pehle msg ke baad yahan store hoga

  final messageController = TextEditingController();
  final scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();

  RxBool showEmoji = false.obs;
  RxBool isLoading = false.obs;
  RxBool isSending = false.obs;
  RxInt myUserId = 0.obs;
  final RxList<TenantChatMessage> messages = <TenantChatMessage>[].obs;
  final ImagePicker _picker = ImagePicker();
  Rx<File?> selectedImage = Rx<File?>(null);
  // Current logged-in user ka ID (apne auth storage se lena)
  // int get myUserId => int.tryParse(StorageService.getUserId() ?? '0') ?? 0;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    myUserId.value = args['userId'] as int;
    landlordName = args['name'] as String? ?? 'Steve Austin';
    propertyTitle =
        args['propertyTitle'] as String? ?? 'Modern Room Near 75 Howard Street';
    address = args['address'] as String? ?? '75 Howard St, San Francisco';
    imageAsset = args['imageAsset'] as String? ?? '';
    final avatarRaw = args['avatar'] as String?;
    avatarAsset = (avatarRaw != null && avatarRaw.isNotEmpty)
        ? AppConstant.imageUrl + avatarRaw
        : '';
    checkIn = args['checkIn'] as String? ?? '24 April 2024';
    checkOut = args['checkOut'] as String? ?? '27 April 2024';
    whichCall = args['whichCall'] as String? ?? '';
    isOnline = args['isOnline'] as bool? ?? false;
    listingId = args['listingId'] as String? ?? '';

    // Agar existing enquiry hai to args se enquiryId milega
    final existingEnquiryId = args['enquiryId'] as int?;
    if (existingEnquiryId != null) {
      enquiryId = existingEnquiryId;
      fetchMessages(); // existing messages load karo
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 70, // compress thoda
        maxWidth: 1600,
      );
      if (picked != null) {
        selectedImage.value = File(picked.path);
        final file = File(picked.path);
        selectedImage.value = file;

        await sendMessage(directImage: file);
      }
    } catch (e) {
      debugPrint('image pick error: $e');
      _showError('Image select nahi ho payi');
    }
  }

  void removeSelectedImage() {
    selectedImage.value = null;
  }

  // ─── GET Messages ─────────────────────────────────────────────────────────
  Future<void> fetchMessages({int page = 1, int limit = 20}) async {
    print('fetchMessages');
    if (enquiryId == null) return;
    try {
      isLoading.value = true;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('token');
      final uri = Uri.parse(
        '${AppConstant.baseUrl}enquiries/$enquiryId/messages?page=$page&limit=$limit',
      );
      print('uri==$uri');
      print('token==$token');
      print('enquiryId==$enquiryId');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('response.statusCode==${response.statusCode}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        final chatResponse = GetAllMessageChatModel.fromJson(body);

        if (chatResponse.success == true) {
          final items = chatResponse.data?.items ?? [];
          SharedPreferences prefs = await SharedPreferences.getInstance();

          String? userString = prefs.getString("user");

          if (userString != null) {
            Map<String, dynamic> userMap = jsonDecode(userString);

            User user = User.fromJson(userMap);
            myUserId.value = user.id!;
          }
          // API latest-first bhej rahi hai, isliye reverse
          final fetched = items.reversed.map((item) {
            final senderId = item.senderId ?? 0;

            final isMe = senderId == myUserId.value;

            final createdAt =
                DateTime.tryParse(item.createdAt ?? '') ?? DateTime.now();

            return TenantChatMessage(
              id: item.id?.toString() ?? '',
              text: item.content ?? '',
              isMe: isMe,
              timeLabel: _formatTime(createdAt),
              showAvatar: !isMe,
              imageUrl: item.attachmentUrl
            );
          }).toList();

          messages.assignAll(fetched);
          _scrollToEnd();
        } else {
          throw Exception(chatResponse.message ?? 'Failed to fetch messages');
        }
      } else {
        // _showError('Messages load nahi ho sake');
      }
    } catch (e) {
      debugPrint("network error:$e");
      // _showError('Network error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ─── SEND Message ─────────────────────────────────────────────────────────
  Future<void> sendMessage({File? directImage}) async {
    debugPrint('sendMsg call');


    final text = messageController.text.trim();
    if (text.isEmpty && directImage == null) return;

    // Optimistically UI mein add karo
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    final tempMsg = TenantChatMessage(
      id: tempId,
      text: text,
      isMe: true,
      timeLabel: _formatTime(DateTime.now()),
      localImage: directImage,
    );
    // messages.add(tempMsg);
    messageController.clear();
    _scrollToEnd();

    try {
      isSending.value = true;

      if (enquiryId == null || enquiryId == 0) {
        // ── FIRST MESSAGE: POST /enquiries ──
        await _createEnquiry(
          text: text,
          imageFile: directImage,
          tempId: tempId,
          tempMsg: tempMsg,
        );
      } else {
        // ── SUBSEQUENT MESSAGES: POST /enquiries/{enquiryId}/messages ──
        await _sendEnquiryMessage(
          text: text,
          imageFile: directImage,
          tempId: tempId,
          tempMsg: tempMsg,
        );
      }
    } catch (e) {
      // Fail hone par temp message remove karo
      // messages.removeWhere((m) => m.id == tempId);
      debugPrint('error:$e');
      // _showError('Message send nahi hua: $e');
    } finally {
      isSending.value = false;
    }
  }

  // ─── POST /enquiries (pehla message) ──────────────────────────────────────
  Future<void> _createEnquiry({
    required String text,
    File? imageFile,
    required String tempId,
    required TenantChatMessage tempMsg,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    final uri = Uri.parse('${AppConstant.baseUrl}enquiries');
    print('uri---$uri');
    print('listingId---$listingId');
    print('token---$token');
    print('content---$text');
    http.Response response;

    if (imageFile != null) {
      // Multipart request for image
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['listingId'] = listingId
        ..fields['content'] = text
        ..files.add(
          await http.MultipartFile.fromPath(
            'chat_attachment',
            imageFile.path,
            contentType: http.MediaType(
              'image',
              imageFile.path.split('.').last,
            ),
          ),
        );
      final streamed = await request.send();
      response = await http.Response.fromStream(streamed);
    } else {
      // Simple JSON request
      response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'listingId': listingId, 'content': text}),
      );
    }
    print('statusCode---${response.statusCode}');
    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);

      final enquiryResponse = EnquiryCreatedModel.fromJson(body);

      if (enquiryResponse.success == true) {
        // enquiryId save karo
        enquiryId = enquiryResponse.data!.enquiry!.id;

        print('enquiryId---$enquiryId');

        // Server se aaye message ka ID
        final serverMessageId = enquiryResponse.data?.message?.id?.toString();
        final serverImageUrl = enquiryResponse.data?.message?.attachmentUrl; // ⚠️ apne model ka field name check karo

        messages.add(tempMsg.copyWith(id: serverMessageId ?? tempMsg.id,imageUrl: serverImageUrl,));
        // final idx = messages.indexWhere((m) => m.id == tempId);
        //
        // if (idx != -1) {
        //   messages[idx] = messages[idx].copyWith(
        //     id: serverMessageId ?? tempId,
        //   );
        // }
      } else {
        print('enquiryResponse.message==${enquiryResponse.message}');
        // throw Exception(
        //   enquiryResponse.message ?? 'Enquiry create failed',
        // );
      }
    } else {
      final body = jsonDecode(response.body);
      final enquiryResponse = EnquiryCreatedModel.fromJson(body);
      print('enquiryResponse.message==${enquiryResponse.message}');
      _showError(enquiryResponse.message.toString());
    }
  }

  // ─── POST /enquiries/{enquiryId}/messages (baad ke messages) ──────────────
  Future<void> _sendEnquiryMessage({
    required String text,
    File? imageFile,
    required String tempId,
    required TenantChatMessage tempMsg,
  }) async {
    print('_sendEnquiryMessage');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    final uri = Uri.parse(
      '${AppConstant.baseUrl}enquiries/$enquiryId/messages',
    );
    print('uri==$uri');
    print('enquiryId==$enquiryId');
    print('text==$text');
    http.Response response;

    if (imageFile != null) {
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['enquiryId'] = enquiryId.toString()
        ..fields['content'] = text
        ..files.add(
          await http.MultipartFile.fromPath(
            'chat_attachment',
            imageFile.path,
            contentType: http.MediaType(
              'image',
              imageFile.path.split('.').last,
            ),
          ),
        );
      final streamed = await request.send();
      response = await http.Response.fromStream(streamed);
    } else {
      response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'enquiryId': enquiryId, 'content': text}),
      );
    }

    debugPrint('response.statusCode:${response.statusCode}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      if (body['success'] != true) {
        throw Exception(body['message'] ?? 'Message send failed');
      }
      // temp message ID update karo
      final newId = body['data']?['id']?.toString();
      final serverImageUrl = body['data']?['attachmentUrl'];
      messages.add(tempMsg.copyWith(id: newId ?? tempMsg.id, imageUrl: serverImageUrl,));
      // if (newId != null) {
      //   final idx = messages.indexWhere((m) => m.id == tempId);
      //   if (idx != -1) {
      //     messages[idx] = messages[idx].copyWith(id: newId);
      //   }
      // }
    } else {
      debugPrint('server error:${response.statusCode}');
      // throw Exception('Server error: ${response.statusCode}');
    }
  }

  void _showError(String msg) {
    Get.snackbar(
      "Alert",
      msg,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade800,
    );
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

  String _formatTime(DateTime t) {
    final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $p';
  }

  @override
  void onClose() {
    messageController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    super.onClose();
  }
}

class TenantChatMessage {
  final String id;
  final String text;
  final bool isMe;
  final String timeLabel;
  final bool isSystem;
  final bool showAvatar;
  final String? imageUrl;
  final File? localImage;
  const TenantChatMessage({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timeLabel,
    this.imageUrl,
    this.localImage,
    this.isSystem = false,
    this.showAvatar = false,
  });

  TenantChatMessage copyWith({
    String? id,
    String? text,
    bool? isMe,
    String? timeLabel,
    bool? isSystem,
    bool? showAvatar,
    String? imageUrl,
    File? localImage,
  }) {
    return TenantChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isMe: isMe ?? this.isMe,
      timeLabel: timeLabel ?? this.timeLabel,
      isSystem: isSystem ?? this.isSystem,
      showAvatar: showAvatar ?? this.showAvatar,
      imageUrl: imageUrl ?? this.imageUrl,
      localImage: localImage ?? this.localImage,
    );
  }
}

// class InquiryChatController extends GetxController{
//   late final String landlordName;
//   late final String propertyTitle;
//   late final String address;
//   late final String imageAsset;
//   late final String avatarAsset;
//   late final String checkIn;
//   late final String checkOut;
//   late final String whichCall;
//   late final bool isOnline;
//
//   final messageController = TextEditingController();
//   final scrollController = ScrollController();
//   final FocusNode focusNode = FocusNode();
//
//   RxBool showEmoji = false.obs;
//   final RxList<TenantChatMessage> messages = <TenantChatMessage>[].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     final args = Get.arguments as Map<String, dynamic>? ?? {};
//     landlordName = args['name'] as String? ?? 'Steve Austin';
//     propertyTitle = args['propertyTitle'] as String? ?? 'Modern Room Near 75 Howard Street';
//     address = args['address'] as String? ?? '75 Howard St, San Francisco';
//     imageAsset = args['imageAsset'] as String? ?? '';
//     avatarAsset = args['avatar'] as String? ??
//         (imageAsset.isNotEmpty ? imageAsset : ProjectImages.landLordProfile);
//     checkIn = args['checkIn'] as String? ?? '24 April 2024';
//     checkOut = args['checkOut'] as String? ?? '27 April 2024';
//     whichCall = args['whichCall'] as String? ?? '';
//     isOnline = args['isOnline'] as bool? ?? true;
//     _seedMessages();
//   }
//
//   void _seedMessages() {
//     messages.assignAll([
//       TenantChatMessage(
//         id: 'sys',
//         text: 'Booking confirmed! You can now chat with the\nLandlord.',
//         isMe: false,
//         timeLabel: '',
//         isSystem: true,
//       ),
//       TenantChatMessage(
//         id: '1',
//         text: 'Hi! Thanks for booking. When would you like to schedule a move-in visit?',
//         isMe: false,
//         timeLabel: '10:30 AM',
//         showAvatar: true,
//       ),
//       TenantChatMessage(
//         id: '2',
//         text: 'Hi Steve, I am available this weekend. Does Saturday work for you?',
//         isMe: true,
//         timeLabel: '10:32 AM',
//       ),
//       TenantChatMessage(
//         id: '3',
//         text: 'Saturday works perfectly. I will send you the exact time shortly.',
//         isMe: false,
//         timeLabel: '10:35 AM',
//         showAvatar: true,
//       ),
//     ]);
//   }
//
//   void sendMessage() {
//     final text = messageController.text.trim();
//     if (text.isEmpty) return;
//     messages.add(
//       TenantChatMessage(
//         id: DateTime.now().millisecondsSinceEpoch.toString(),
//         text: text,
//         isMe: true,
//         timeLabel: _formatTime(DateTime.now()),
//       ),
//     );
//     messageController.clear();
//     _scrollToEnd();
//   }
//
//   void _scrollToEnd() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (scrollController.hasClients) {
//         scrollController.animateTo(
//           scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 250),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }
//
//   String _formatTime(DateTime t) {
//     final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
//     final m = t.minute.toString().padLeft(2, '0');
//     final p = t.hour >= 12 ? 'PM' : 'AM';
//     return '$h:$m $p';
//   }
//
//   @override
//   void onClose() {
//     messageController.dispose();
//     scrollController.dispose();
//     super.onClose();
//   }
// }
