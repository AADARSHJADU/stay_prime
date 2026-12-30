import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/model/login_model.dart';
import '../../../tenant_flow/bottom_chat/controller/tenant_message_list_controller.dart';
import '../../../tenant_flow/bottom_chat/model/get_chat_list_model.dart';
import '../../../utils/app_constant.dart';

enum MessageFilterTab { all, unread, activeLeads, archived }

class MessageConversation {
  MessageConversation({
    required this.id,
    required this.name,
    required this.propertyTitle,
    required this.snippet,
    required this.timeAgo,
    required this.unreadCount,
    required this.isOnline,
    required this.tab,
  });

  final String id;
  final String name;
  final String propertyTitle;
  final String snippet;
  final String timeAgo;
  final int unreadCount;
  final bool isOnline;
  final MessageFilterTab tab;
}

class MessageController extends GetxController {
  final searchController = TextEditingController();
  final Rx<MessageFilterTab> selectedTab = MessageFilterTab.all.obs;
  final RxString searchQuery = ''.obs;

  final ScrollController scrollController = ScrollController();
  // Pagination
  int _currentPage = 1;
  final int _limit = 10;
  bool _hasNextPage = true;
  final RxBool isLoading = false.obs;
  final RxBool isPaginationLoading = false.obs;
  final RxList<TenantChatListItem> allChats = <TenantChatListItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    fetchChatList();

    // Scroll ke end par pagination trigger
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100) {
        _loadMore();
      }
    });
  }

  final List<MessageConversation> conversations = [
    MessageConversation(
      id: '1',
      name: 'Tim David',
      propertyTitle: '2 BHK Apartment in San Francisco',
      snippet: 'Hi, I am interested in this property.Is it still available?',
      timeAgo: '2m ago',
      unreadCount: 2,
      isOnline: true,
      tab: MessageFilterTab.unread,
    ),
    MessageConversation(
      id: '2',
      name: 'Sarah Lee',
      propertyTitle: '1 BHK Apartment in Oakland',
      snippet: 'Could we schedule a visit this weekend?',
      timeAgo: '15m ago',
      unreadCount: 1,
      isOnline: true,
      tab: MessageFilterTab.unread,
    ),
    MessageConversation(
      id: '3',
      name: 'James Wilson',
      propertyTitle: 'Studio in San Jose',
      snippet: 'Thank you for the quick reply!',
      timeAgo: '1h ago',
      unreadCount: 0,
      isOnline: false,
      tab: MessageFilterTab.activeLeads,
    ),
    MessageConversation(
      id: '4',
      name: 'Emma Brown',
      propertyTitle: '3 BHK House in Berkeley',
      snippet: 'Is parking included in the rent?',
      timeAgo: '3h ago',
      unreadCount: 0,
      isOnline: true,
      tab: MessageFilterTab.activeLeads,
    ),
    MessageConversation(
      id: '5',
      name: 'Michael Chen',
      propertyTitle: '2 BHK Apartment in San Francisco',
      snippet: 'I will confirm by tomorrow.',
      timeAgo: 'Yesterday',
      unreadCount: 0,
      isOnline: false,
      tab: MessageFilterTab.activeLeads,
    ),
    MessageConversation(
      id: '6',
      name: 'Lisa Park',
      propertyTitle: '1 BHK in Fremont',
      snippet: 'Lease signed. Thanks!',
      timeAgo: '2 days ago',
      unreadCount: 0,
      isOnline: false,
      tab: MessageFilterTab.archived,
    ),
    MessageConversation(
      id: '7',
      name: 'David Miller',
      propertyTitle: '2 BHK in Palo Alto',
      snippet: 'Please share the floor plan.',
      timeAgo: '3 days ago',
      unreadCount: 0,
      isOnline: false,
      tab: MessageFilterTab.archived,
    ),
    MessageConversation(
      id: '8',
      name: 'Anna Garcia',
      propertyTitle: 'Studio in San Francisco',
      snippet: 'When can I move in?',
      timeAgo: '5 days ago',
      unreadCount: 0,
      isOnline: false,
      tab: MessageFilterTab.activeLeads,
    ),
    MessageConversation(
      id: '9',
      name: 'Robert Kim',
      propertyTitle: '2 BHK Apartment in San Francisco',
      snippet: 'Hi, I am interested in this property.',
      timeAgo: '1 week ago',
      unreadCount: 0,
      isOnline: false,
      tab: MessageFilterTab.archived,
    ),
  ];

  int countFor(MessageFilterTab tab) {
    switch (tab) {
      case MessageFilterTab.all:
        return conversations.length;
      case MessageFilterTab.unread:
        return conversations.where((c) => c.unreadCount > 0).length;
      case MessageFilterTab.activeLeads:
        return conversations.where((c) => c.tab == MessageFilterTab.activeLeads).length;
      case MessageFilterTab.archived:
        return conversations.where((c) => c.tab == MessageFilterTab.archived).length;
    }
  }

  String tabLabel(MessageFilterTab tab) {
    switch (tab) {
      case MessageFilterTab.all:
        return 'All';
      case MessageFilterTab.unread:
        return 'Unread';
      case MessageFilterTab.activeLeads:
        return 'Active Leads';
      case MessageFilterTab.archived:
        return 'Archived';
    }
  }

  // List<MessageConversation> get filteredConversations {
  //   final query = searchQuery.value.trim().toLowerCase();
  //   Iterable<MessageConversation> list = conversations;
  //
  //   switch (selectedTab.value) {
  //     case MessageFilterTab.unread:
  //       list = list.where((c) => c.unreadCount > 0);
  //       break;
  //     case MessageFilterTab.activeLeads:
  //       list = list.where((c) => c.tab == MessageFilterTab.activeLeads);
  //       break;
  //     case MessageFilterTab.archived:
  //       list = list.where((c) => c.tab == MessageFilterTab.archived);
  //       break;
  //     case MessageFilterTab.all:
  //       break;
  //   }
  //
  //   if (query.isNotEmpty) {
  //     list = list.where(
  //       (c) =>
  //           c.name.toLowerCase().contains(query) ||
  //           c.propertyTitle.toLowerCase().contains(query) ||
  //           c.snippet.toLowerCase().contains(query),
  //     );
  //   }
  //
  //   return list.toList();
  // }
  // ── filteredConversations ab allChats se ──
  List<TenantChatListItem> get filteredConversations {
    final query = searchQuery.value.trim().toLowerCase();
    Iterable<TenantChatListItem> list = allChats;

    switch (selectedTab.value) {
      case MessageFilterTab.unread:
        list = list.where((c) => c.isUnread);
        break;
      case MessageFilterTab.activeLeads:
        list = list.where((c) => c.filter == ChatListFilter.active);
        break;
      case MessageFilterTab.archived:
        list = list.where((c) => c.filter == ChatListFilter.completed);
        break;
      case MessageFilterTab.all:
        break;
    }

    if (query.isNotEmpty) {
      list = list.where(
            (c) =>
        c.name.toLowerCase().contains(query) ||
            c.propertyTitle.toLowerCase().contains(query) ||
            c.lastMessage.toLowerCase().contains(query),
      );
    }
    return list.toList();
  }
  void selectTab(MessageFilterTab tab) {
    selectedTab.value = tab;
  }

  void onMoreMenu() {
    Get.snackbar('Menu', 'Message options — coming soon', snackPosition: SnackPosition.BOTTOM);
  }

  late VoidCallback _listener;

  @override
  void onClose() {

    searchController.removeListener(_listener);

    searchController.dispose();

    super.onClose();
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

      // userId SharedPreferences mein 'user' JSON se nikalo
      int myUserId = 0;
      final userString = prefs.getString('user');
      if (userString != null) {
        final user = User.fromJson(jsonDecode(userString) as Map<String, dynamic>);
        myUserId = user.id ?? 0;
      }

      final uri = Uri.parse(
        '${AppConstant.baseUrl}enquiries/conversations?page=$_currentPage&limit=$_limit',
      );
      print('ChatList URI: $uri');

      final response = await http.get(uri, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      });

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
            final filter = _statusToFilter(item.status ?? '');

            final isUnread = (item.latestMessage?.isRead == false) &&
                (item.latestMessage?.senderId != myUserId);

            final createdAt =
                DateTime.tryParse(item.latestMessage?.createdAt ?? '') ??
                    DateTime.tryParse(item.createdAt ?? '') ??
                    DateTime.now();

            final avatarRaw = item.interlocutor?.profilePicUrl ?? '';
            final avatarUrl = avatarRaw.isNotEmpty
                ? AppConstant.imageUrl + avatarRaw
                : '';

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
              name: item.interlocutor?.name ?? 'Tenant',
              lastMessage: item.latestMessage?.content ?? '',
              timeLabel: _formatTime(createdAt),
              avatarUrl: avatarUrl,
              propertyTitle: item.listing?.title ?? '',
              propertyImageUrl: propertyImageUrl,
              address: locationParts.join(', '),
              listingId: item.listing?.id?.toString() ?? '',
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
      }
    } catch (e) {
      print('ChatList error: $e');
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



  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final diff = now.difference(t);
    if (diff.inDays == 0) {
      var h = t.hour;
      final am = h >= 12 ? 'PM' : 'AM';
      if (h == 0) h = 12; else if (h > 12) h -= 12;
      final m = t.minute.toString().padLeft(2, '0');
      return '$h:$m $am';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[t.weekday - 1];
    } else {
      return '${t.day}/${t.month}/${t.year}';
    }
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
  // @override
  // void onClose() {
  //   searchController.dispose();
  //   super.onClose();
  // }
}
