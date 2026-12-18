import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/utils/images.dart';
import '../../utils/app_color.dart';
import '../controller/notification_controller.dart' show NotificationController;
import '../model/get_notification_model.dart';

class NotificationScreen extends StatelessWidget {
  NotificationScreen({super.key});

  final NotificationController controller = Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return Scaffold(
      backgroundColor: const Color(0xffF9FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.primaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: Get.back,
        ),
        centerTitle: true,
        title: Text(
          'Notifications',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(() {
        if (c.isLoading.value && c.notifications.isEmpty) {
          return  Center(child: CircularProgressIndicator(
            color: AppColor.primaryColor,strokeWidth: 3,
          ));
        }

        if (c.errorMessage.value.isNotEmpty && c.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  c.errorMessage.value,
                  style: GoogleFonts.poppins(fontSize: 13, color: Colors.red),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: c.refresh,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (c.notifications.isEmpty) {
          return Center(
            child: Text(
              'No notifications yet',
              style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xff7E7E7E)),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: c.refresh,
          color: AppColor.primaryColor,strokeWidth: 3,
          child: ListView.separated(
            controller: c.scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: c.notifications.length + 1, // +1 for footer loader
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == c.notifications.length) {
                return _footer(c);
              }
              return _notificationTile(c, c.notifications[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _footer(NotificationController c) {
    return Obx(() {
      if (c.isLoadingMore.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }
      if (!c.hasNextPage.value && c.notifications.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              'No more notifications',
              style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xff9CA3AF)),
            ),
          ),
        );
      }
      return const SizedBox.shrink();
    });
  }

  Widget _notificationTile(
      NotificationController c,
      GetNotificationListDataModel item,
      ) {
    final unread = item.isRead == false;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        margin: const EdgeInsets.only(bottom: 0),
        decoration: BoxDecoration(
          color: const Color(0xffFCEEEE),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.delete_outline, color: Color(0xffD64545)),
      ),
      confirmDismiss: (direction) async {
        return await _confirmDelete(Get.context!);
      },
      onDismissed: (direction) {
        c.removeNotification(item);
      },
      child: Container(
        // padding: const EdgeInsets.all(14),
        // decoration: BoxDecoration(
        //   color: Colors.white,
        //   borderRadius: BorderRadius.circular(10),
        //   border: unread
        //       ? Border.all(color: AppColor.primaryColor.withOpacity(0.25))
        //       : Border.all(color: const Color(0xffE5E7EB)),
        //   boxShadow: [
        //     BoxShadow(
        //       color: Colors.black.withOpacity(0.03),
        //       blurRadius: 6,
        //       offset: const Offset(0, 2),
        //     ),
        //   ],
        // ),
        padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              // border: unread
              //     ? Border.all(color: AppColor.primaryColor.withOpacity(0.25))
              //     : Border.all(color: const Color(0xffE5E7EB)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(ProjectImages.notificationIcon,width: 25,height: 25,),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColor.textColor,
                          ),
                        ),
                      ),
                      if (unread)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 6, right: 6, top: 2),
                          decoration: BoxDecoration(
                            color: AppColor.primaryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      // ---- Delete icon button ----
                      InkWell(
                        onTap: () async {
                          final confirmed = await _confirmDelete(Get.context!);
                          if (confirmed == true) {
                            c.removeNotification(item);
                          }
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: const Color(0xff9CA3AF),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.message ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xff7E7E7E),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.timeAgo(item.createdAt),
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: const Color(0xff9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Delete Notification',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to delete this notification?',
          style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xff7E7E7E)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.poppins(color: const Color(0xff7E7E7E))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: GoogleFonts.poppins(color: const Color(0xffD64545))),
          ),
        ],
      ),
    );
  }


  // Widget _notificationTile(
  //     NotificationController c,
  //     GetNotificationListDataModel item,
  //     ) {
  //   final unread = item.isRead == false;
  //
  //   return Container(
  //     padding: const EdgeInsets.all(14),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(10),
  //       // border: unread
  //       //     ? Border.all(color: AppColor.primaryColor.withOpacity(0.25))
  //       //     : Border.all(color: const Color(0xffE5E7EB)),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.2),
  //           blurRadius: 6,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         SvgPicture.asset(ProjectImages.notificationIcon,width: 25,height: 25,),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Row(
  //                 children: [
  //                   Expanded(
  //                     child: Text(
  //                       item.title ?? '',
  //                       style: GoogleFonts.poppins(
  //                         fontSize: 13,
  //                         fontWeight: FontWeight.w600,
  //                         color: AppColor.textColor,
  //                       ),
  //                     ),
  //                   ),
  //                   if (unread)
  //                     Container(
  //                       width: 7,
  //                       height: 7,
  //                       margin: const EdgeInsets.only(left: 6, top: 2),
  //                       decoration: BoxDecoration(
  //                         color: AppColor.primaryColor,
  //                         shape: BoxShape.circle,
  //                       ),
  //                     ),
  //                 ],
  //               ),
  //               const SizedBox(height: 4),
  //               Text(
  //                 item.message ?? '',
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 11.5,
  //                   color: const Color(0xff7E7E7E),
  //                   height: 1.4,
  //                 ),
  //               ),
  //               const SizedBox(height: 6),
  //               Text(
  //                 c.timeAgo(item.createdAt),
  //                 style: GoogleFonts.poppins(
  //                   fontSize: 10,
  //                   color: const Color(0xff9CA3AF),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}