import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/utils/images.dart';


import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stay_prime/tenant_flow/core/tenant_access_guard.dart';
import 'package:stay_prime/utils/app_constant.dart';
import 'package:stay_prime/utils/images.dart';

import '../../../auth/model/login_model.dart';
import '../../../landlord_flow/profile/controller/profile_controller.dart';
import '../../core/tenant_session_service.dart';
import '../model/get_chat_list_model.dart';

enum ChatListFilter { all, unread, active, upcoming, completed }

class TenantChatListItem {
  TenantChatListItem({
    required this.id,
    required this.enquiryId,
    required this.name,
    required this.lastMessage,
    required this.timeLabel,
    required this.avatarUrl,
    required this.propertyTitle,
    required this.propertyImageUrl,
    required this.address,
    required this.listingId,
    required this.filter,
    this.isUnread = false,
    this.isOnline = true,
    this.unreadCount = 0,
    this.interlocutorId = 0,
    this.purpose = 'rent',
    this.salePrice,
    this.currency = 'USD',
    this.city = '',
    this.state = '',
    this.country = '',
    this.listingCode = '',
  });

  final String id;
  final String enquiryId;   // chat open karte waqt pass hoga
  final String name;
  final String lastMessage;
  final String timeLabel;
  final String avatarUrl;      // network URL
  final String propertyTitle;
  final String propertyImageUrl;
  final String address;
  final String listingId;
  final ChatListFilter filter;
  final bool isUnread;
  final bool isOnline;
  final int unreadCount;
  final int interlocutorId;   // 👈 NEW field
  final String purpose;
  final double? salePrice;
  final String currency;
  final String city;
  final String state;
  final String country;
  final String listingCode;
}

class TenantMessageListController extends GetxController {
  final RxInt selectedFilterIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isPaginationLoading = false.obs;

  // Pagination
  int _currentPage = 1;
  final int _limit = 10;
  bool _hasNextPage = true;

  final RxList<TenantChatListItem> allChats = <TenantChatListItem>[].obs;

  final ScrollController scrollController = ScrollController();

  final List<String> filterLabels = const [
    'All',
    'Unread',
    'Active',
    'Upcoming',
    'Completed',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchChatList();

    // Scroll ke end par pagination trigger
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100) {
        _loadMore();
      }
    });
  }

  // ─── GET /enquiries/conversations ─────────────────────────────────────────
  Future<void> fetchChatList({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasNextPage = true;
      allChats.clear();
    }

    if (!_hasNextPage) return;

    try {
      isLoading.value = true;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      int myUserId = 0;
      final userString = prefs.getString('user');
      if (userString != null) {
        final user = User.fromJson(jsonDecode(userString) as Map<String, dynamic>);
        myUserId = user.id ?? 0;
      }
      // final myUserId = int.tryParse(prefs.getString('userId') ?? '0') ?? 0;
      // final myUserId = prefs.getInt('userId') ?? 0;

      final uri = Uri.parse(
        '${AppConstant.baseUrl}enquiries/conversations?page=$_currentPage&limit=$_limit',
      );

      print('ChatList URI: $uri');
      print('ChatList token: $token');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          // 'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6NSwicm9sZSI6InRlbmFudCIsImlhdCI6MTc4MjgxMDAzMywiZXhwIjoxNzgzNDE0ODMzfQ.hV7gPIXAS2JKQ71aqc9D0BLtgzXURFlYR5P9dcMVius',
        },
      );
      print(response.body);
      print('ChatList status: ${response.statusCode}');
      print('ChatList body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final chatResponse = GetChatListModel.fromJson(body);

        if (chatResponse.success == true) {
          final items = chatResponse.data?.items ?? [];
          final pagination = chatResponse.data?.pagination;

          _hasNextPage = pagination?.hasNextPage ?? false;
          _currentPage++;

          final fetched = items.map((item) {
            // Status se filter determine karo
            final filter = _statusToFilter(item.status ?? '');

            // unread check — agar latestMessage unread hai aur sender tenant nahi hai
            final isUnread = (item.latestMessage?.isRead == false) &&
                (item.latestMessage?.senderId != myUserId);

            // Time format
            final createdAt =
                DateTime.tryParse(item.latestMessage?.createdAt ?? '') ??
                    DateTime.tryParse(item.createdAt ?? '') ??
                    DateTime.now();

            // Avatar URL
            final avatarRaw = item.interlocutor?.profilePicUrl ?? '';
            final avatarUrl = avatarRaw.isNotEmpty
                ? AppConstant.imageUrl + avatarRaw
                : '';

            // Property image
            final imgRaw = item.listing?.image ?? '';
            final propertyImageUrl =
            imgRaw.isNotEmpty ? AppConstant.imageUrl + imgRaw : '';

            final locationParts = [
              item.listing?.city ?? '',
              item.listing?.state ?? '',
              item.listing?.country ?? '',
            ].where((e) => e.trim().isNotEmpty).toList();
            return TenantChatListItem(
              id: item.id?.toString() ?? '',
              enquiryId: item.id?.toString() ?? '',
              name: item.interlocutor?.name ?? 'Landlord',
              lastMessage: item.latestMessage?.content ?? '',
              timeLabel: _formatTime(createdAt),
              avatarUrl: avatarUrl,
              propertyTitle: item.listing?.title ?? '',
              propertyImageUrl: propertyImageUrl,
              address: locationParts.join(', '),
              listingId: item.listing?.id.toString() ?? '0',
              filter: filter,
              isUnread: isUnread,
              unreadCount: item.unreadCount ?? 0,
              isOnline: false,
              interlocutorId: item.interlocutor?.id ?? 0,
              purpose: item.listing?.purpose ?? 'rent',
              salePrice: item.listing?.salePrice,
              currency: item.listing?.currency ?? 'USD',
              city: item.listing?.city ?? '',
              state: item.listing?.state ?? '',
              country: item.listing?.country ?? '',
              listingCode: item.listing?.listingCode ?? '',
            );
          }).toList();

          allChats.addAll(fetched);
        }
      } else {
        // Get.snackbar('Error', 'Chat list load nahi ho sake',
        //     backgroundColor: const Color(0xffffdddd));
      }
    } catch (e, stackTrace) {
      print('ChatList error: $e');
      print(stackTrace);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadMore() async {
    if (isPaginationLoading.value || !_hasNextPage) return;
    isPaginationLoading.value = true;
    await fetchChatList();
    isPaginationLoading.value = false;
  }

  // enquiry status → ChatListFilter
  ChatListFilter _statusToFilter(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return ChatListFilter.active;
      case 'upcoming':
        return ChatListFilter.upcoming;
      case 'completed':
      case 'closed':
        return ChatListFilter.completed;
      default:
        return ChatListFilter.active;
    }
  }

  List<TenantChatListItem> get filteredChats {
    final currentIndex = selectedFilterIndex.value;
    final query = searchQuery.value.trim().toLowerCase();
    final currentFilter = ChatListFilter.values[currentIndex];

    return allChats.where((chat) {
      bool matchesFilter;
      switch (currentFilter) {
        case ChatListFilter.all:
          matchesFilter = true;
          break;
        case ChatListFilter.unread:
          matchesFilter = chat.isUnread;
          break;
        case ChatListFilter.active:
          matchesFilter = chat.filter == ChatListFilter.active;
          break;
        case ChatListFilter.upcoming:
          matchesFilter = chat.filter == ChatListFilter.upcoming;
          break;
        case ChatListFilter.completed:
          matchesFilter = chat.filter == ChatListFilter.completed;
          break;
      }
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return chat.name.toLowerCase().contains(query) ||
          chat.lastMessage.toLowerCase().contains(query);
    }).toList();
  }

  void selectFilter(int index) {
    if (index < 0 || index >= filterLabels.length) return;
    selectedFilterIndex.value = index;
  }

  void updateSearch(String value) => searchQuery.value = value;

  final ProfileController profileController = Get.put(ProfileController());

  void openChat(TenantChatListItem item) async {

      await profileController.fetchProfile();

      if(profileController.isSubscription.value) {
        TenantSessionService.to.activateSubscription("0");
      }

      await TenantAccessGuard.openLandlordChat({
      'whichCall': item.purpose == 'sale' ? 'saleChat' : 'msgList',
      'enquiryId': item.enquiryId,
      'listingId': item.listingId,
      'name': item.name,
      'propertyTitle': item.propertyTitle,
      'address': item.address,
      'imageAsset': item.propertyImageUrl,
      'avatar': item.avatarUrl,
      'checkIn': '',
      'checkOut': '',
      'isOnline': item.isOnline,
      'userId': item.interlocutorId,
      'purpose': item.purpose,
      'salePrice': item.salePrice,
      'currency': item.currency,
      'city': item.city,
      'state': item.state,
      'country': item.country,
      'listingCode': item.listingCode,
    });

      fetchChatList(isRefresh: true);
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inDays == 0) {
      final h = t.hour > 12 ? t.hour - 12 : (t.hour == 0 ? 12 : t.hour);
      final m = t.minute.toString().padLeft(2, '0');
      final p = t.hour >= 12 ? 'PM' : 'AM';
      return '$h:$m $p';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[t.weekday - 1];
    } else {
      return '${t.day}/${t.month}/${t.year}';
    }
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

}
/*enum ChatListFilter { all, unread, active, upcoming, completed }

class TenantChatListItem {
  TenantChatListItem({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.timeLabel,
    required this.avatarAsset,
    required this.propertyTitle,
    required this.address,
    required this.checkIn,
    required this.checkOut,
    required this.filter,
    this.isUnread = false,
    this.isOnline = true,
  });

  final String id;
  final String name;
  final String lastMessage;
  final String timeLabel;
  final String avatarAsset;
  final String propertyTitle;
  final String address;
  final String checkIn;
  final String checkOut;
  final ChatListFilter filter;
  final bool isUnread;
  final bool isOnline;
}

class TenantMessageListController extends GetxController {
  final RxInt selectedFilterIndex = 0.obs;
  final RxString searchQuery = ''.obs;

  final List<String> filterLabels = const [
    'All',
    'Unread',
    'Active',
    'Upcoming',
    'Completed',
  ];

  final List<TenantChatListItem> _allChats = [
    TenantChatListItem(
      id: '1',
      name: 'Steve Austin',
      lastMessage: 'Hello landlord',
      timeLabel: '09:01 AM',
      avatarAsset: ProjectImages.personImg,
      propertyTitle: 'Modern Room Near 75 Howard Street',
      address: '75 Howard St, San Francisco',
      checkIn: '26 April 2026',
      checkOut: '01 May 2026',
      filter: ChatListFilter.active,
      isUnread: true,
    ),
    TenantChatListItem(
      id: '2',
      name: 'Steve Austin',
      lastMessage: 'Hello landlord',
      timeLabel: '09:01 AM',
      avatarAsset: ProjectImages.personImg,
      propertyTitle: 'Modern Room Near 75 Howard Street',
      address: '75 Howard St, San Francisco',
      checkIn: '26 April 2026',
      checkOut: '01 May 2026',
      filter: ChatListFilter.upcoming,
    ),
    TenantChatListItem(
      id: '3',
      name: 'Steve Austin',
      lastMessage: 'Hello landlord',
      timeLabel: '09:01 AM',
      avatarAsset: ProjectImages.personImg,
      propertyTitle: 'Modern Room Near 75 Howard Street',
      address: '75 Howard St, San Francisco',
      checkIn: '26 April 2026',
      checkOut: '01 May 2026',
      filter: ChatListFilter.completed,
    ),
    TenantChatListItem(
      id: '4',
      name: 'Steve Austin',
      lastMessage: 'Hello landlord',
      timeLabel: '09:01 AM',
      avatarAsset: ProjectImages.personImg,
      propertyTitle: 'Modern Room Near 75 Howard Street',
      address: '75 Howard St, San Francisco',
      checkIn: '26 April 2026',
      checkOut: '01 May 2026',
      filter: ChatListFilter.unread,
      isUnread: true,
    ),
    TenantChatListItem(
      id: '5',
      name: 'Steve Austin',
      lastMessage: 'Hello landlord',
      timeLabel: '09:01 AM',
      avatarAsset: ProjectImages.personImg,
      propertyTitle: 'Modern Room Near 75 Howard Street',
      address: '75 Howard St, San Francisco',
      checkIn: '26 April 2026',
      checkOut: '01 May 2026',
      filter: ChatListFilter.active,
    ),
  ];

  // ChatListFilter get currentFilter =>
  //     ChatListFilter.values[selectedFilterIndex.value];
  List<TenantChatListItem> get filteredChats {
    final currentIndex = selectedFilterIndex.value;
    final query = searchQuery.value.trim().toLowerCase();

    final currentFilter = ChatListFilter.values[currentIndex];

    return _allChats.where((chat) {

      bool matchesFilter;

      switch (currentFilter) {
        case ChatListFilter.all:
          matchesFilter = true;
          break;

        case ChatListFilter.unread:
          matchesFilter = chat.isUnread;
          break;

        case ChatListFilter.active:
          matchesFilter = chat.filter == ChatListFilter.active;
          break;

        case ChatListFilter.upcoming:
          matchesFilter = chat.filter == ChatListFilter.upcoming;
          break;

        case ChatListFilter.completed:
          matchesFilter = chat.filter == ChatListFilter.completed;
          break;
      }

      if (!matchesFilter) return false;

      if (query.isEmpty) return true;

      return chat.name.toLowerCase().contains(query) ||
          chat.lastMessage.toLowerCase().contains(query);
    }).toList();
  }
  // List<TenantChatListItem> get filteredChats {
  //   final query = searchQuery.value.trim().toLowerCase();
  //   return _allChats.where((chat) {
  //     final matchesFilter = _matchesFilter(chat);
  //     if (!matchesFilter) return false;
  //     if (query.isEmpty) return true;
  //     return chat.name.toLowerCase().contains(query) ||
  //         chat.lastMessage.toLowerCase().contains(query);
  //   }).toList();
  // }

  // bool _matchesFilter(TenantChatListItem chat) {
  //   switch (currentFilter) {
  //     case ChatListFilter.all:
  //       return true;
  //     case ChatListFilter.unread:
  //       return chat.isUnread;
  //     case ChatListFilter.active:
  //       return chat.filter == ChatListFilter.active;
  //     case ChatListFilter.upcoming:
  //       return chat.filter == ChatListFilter.upcoming;
  //     case ChatListFilter.completed:
  //       return chat.filter == ChatListFilter.completed;
  //   }
  // }

  void selectFilter(int index) {
    if (index < 0 || index >= filterLabels.length) return;
    selectedFilterIndex.value = index;
  }

  void updateSearch(String value) => searchQuery.value = value;

  void openChat(TenantChatListItem item) {
    TenantAccessGuard.openLandlordChat({
      'whichCall': 'msgList',
      'name': item.name,
      'propertyTitle': item.propertyTitle,
      'address': item.address,
      'imageAsset': ProjectImages.propertyImg,
      'avatar': item.avatarAsset,
      'checkIn': item.checkIn,
      'checkOut': item.checkOut,
      'isOnline': item.isOnline,
    });
  }*/








