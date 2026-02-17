import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:tryde/dummy_api_data/food/provider/food_provider.dart';
import 'package:tryde/features/customer/food/food_main_screen.dart';
import 'package:tryde/features/customer/screens/home/home_main_screen.dart';
import 'package:tryde/firebase_options.dart';
import 'package:tryde/providers/address_provider.dart';
import 'package:tryde/providers/food_provider/cart_provider.dart';
import 'package:tryde/providers/food_provider/global_search_provider.dart';
import 'package:tryde/providers/food_provider/order_provider.dart';
import 'package:tryde/providers/local_provider.dart';
import 'package:tryde/providers/location_provider.dart';
import 'package:tryde/providers/login_provider.dart';
import 'package:tryde/providers/profile_provider.dart';
import 'package:tryde/providers/food_provider/restaurant_provider.dart';
import 'package:tryde/providers/food_provider/wishlist_provider.dart';
import 'package:tryde/providers/ride/create_ride_provider.dart';
import 'package:tryde/providers/user_profile_provider.dart';
import 'providers/food_provider/my_order_provider.dart';
import 'providers/theme_provider.dart';
import 'app.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('🔔 Background message: ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  NotificationSettings settings = await FirebaseMessaging.instance
      .requestPermission(alert: true, badge: true, sound: true);

  String? token = await FirebaseMessaging.instance.getToken();
  debugPrint('🔥 FCM TOKEN: $token');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => MyOrdersProvider()),
        ChangeNotifierProvider(create: (_) => CreateRideProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => RestaurantProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => GlobalSearchProvider()),
        ChangeNotifierProvider(create: (_) => FoodBottomNavScreenProvider()),
        ChangeNotifierProvider(create: (_) => HomeBottomNavScreenProvider()),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        ChangeNotifierProvider(create: (_) => MealProvider()..loadCategories()),
      ],
      child: const MyApp(),
    ),
  );
}
