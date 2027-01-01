import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/auth/screens/splash_screen.dart';
import 'package:stay_prime/socket_service/socket_service.dart';
import 'package:stay_prime/socket_service/stripe_service.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'common/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ensure persisted session state is ready before any screen renders.
  try {
    await Get.putAsync(
      () => TenantSessionService().init(),
      permanent: true,
    );
    debugPrint('✅ TenantSessionService initialized');
  } catch (e, st) {
    debugPrint('❌ TenantSessionService initialization error: $e');
    debugPrint('$st');
  }

  // Instant UI render - Show Splash Screen immediately
  runApp(const MyApp());

  try {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]).catchError((e) => debugPrint('Orientation lock skipped: $e'));

    // Firebase initialization
    await Firebase.initializeApp();

    // Register background notification handler
    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    debugPrint('✅ Firebase initialized successfully');

  } catch (e, st) {
    debugPrint('❌ Firebase initialization error: $e');
    debugPrint('$st');
  }

  // Initialize remaining services after app launch
  initializeServices();
}

Future<void> initializeServices() async {

  // Stripe initialization
  try {
    await StripeService.init();
    debugPrint('✅ Stripe initialized');
  } catch (e, st) {
    debugPrint('❌ Stripe initialization error: $e');
    debugPrint('$st');
  }

  // Socket service
  try {
    Get.put(SocketService(), permanent: true);
    debugPrint('✅ SocketService initialized');
  } catch (e, st) {
    debugPrint('❌ SocketService initialization error: $e');
    debugPrint('$st');
  }

  // Tenant session fallback if pre-runApp init failed
  if (!Get.isRegistered<TenantSessionService>()) {
    try {
      await Get.putAsync(
            () => TenantSessionService().init(),
        permanent: true,
      );

      debugPrint('✅ TenantSessionService initialized');

    } catch (e, st) {
      debugPrint('❌ TenantSessionService initialization error: $e');
      debugPrint('$st');
    }
  }

  // Notification service
  try {
    await Get.putAsync(
          () => NotificationService().init(),
      permanent: true,
    ).timeout(const Duration(seconds: 8));

    debugPrint('✅ NotificationService initialized');

  } catch (e, st) {
    debugPrint('❌ NotificationService initialization error: $e');
    debugPrint('$st');
  }

  debugPrint('✅ Services initialization finished');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stay Prime',
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: SplashScreen(),
    );
  }
}



/*
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stay_prime/auth/screens/splash_screen.dart';
import 'package:stay_prime/socket_service/socket_service.dart';
import 'package:stay_prime/socket_service/stripe_service.dart';
import 'package:stay_prime/tenant_flow/core/tenant_session_service.dart';
import 'common/notification_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await StripeService.init();
  Get.put(SocketService(), permanent: true);

  runApp(const MyApp());
  getOp();
}

Future<void> getOp() async {
  try {
    await Get.putAsync(
          () => TenantSessionService().init(),
      permanent: true,
    );
  } catch (e, st) {
    debugPrint('❌ TenantSessionService init error: $e');
    Get.snackbar(
      'Error',
      '$st',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    debugPrint('$st');
  }

  try {
    await Get.putAsync(
          () => NotificationService().init(),
      permanent: true,
    ).timeout(const Duration(seconds: 8));
  } catch (e, st) {
    Get.snackbar(
      'Error',
      '$st',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    debugPrint('❌ NotificationService init error: $e');
    debugPrint('$st');
  }

  debugPrint('✅ Services init finished');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stay Prime',
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: SplashScreen(),
    );
  }
}
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//   ]);
//   await Firebase.initializeApp();
//   FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
//   await StripeService.init();
//   Get.put(SocketService(), permanent: true);
//
//   runApp(const MyApp());
//    getOp();
// }
//
// Future<void> getOp() async {
//   try {
//     await Get.putAsync(
//           () => NotificationService().init(),
//     );
//
//     await Get.putAsync(
//           () => TenantSessionService().init(),
//     );
//
//     debugPrint('✅ All services initialized');
//   } catch (e, stackTrace) {
//     debugPrint('❌ Service initialization error: $e');
//     debugPrint('$stackTrace');
//   }
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Stay Prime',
//       theme: ThemeData(
//         textTheme: GoogleFonts.poppinsTextTheme(),
//       ),
//       // home: TenantBottomNavScreen(),
//       //home: TenantSeeAllScreen(),
//       home: SplashScreen(),
//     );
//   }
// }


*/
