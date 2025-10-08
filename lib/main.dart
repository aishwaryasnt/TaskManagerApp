import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:task_manager_app/Pages/Home/tab_bar.dart';
import 'package:task_manager_app/Pages/Login/login_page.dart';
import 'package:task_manager_app/notification.dart';
import 'package:task_manager_app/provider/auth_provider.dart';
import 'package:task_manager_app/model/task_model.dart';
import 'package:task_manager_app/provider/theme_provider.dart';
import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:task_manager_app/util/appTranslations.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDobkBLSUpPh3lWnIUf4MeYYE3I1BlD2CI",
      authDomain: "taskmanagerapp-5e00e.firebaseapp.com",
      projectId: "taskmanagerapp-5e00e",
      storageBucket: "taskmanagerapp-5e00e.firebasestorage.app",
      messagingSenderId: "273297091547",
      appId: "1:273297091547:android:3f57dd31b6b26be5e755fe",
      measurementId: null,
    ),
  );
  // await NotificationService().init();
  final notificationService = NotificationService();
  await notificationService.initialize();
  tz.initializeTimeZones();
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await Hive.initFlutter();
  Hive.registerAdapter(TaskModelAdapter());
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}



// Future<void> requestExactAlarmPermission() async {
//   if (Platform.isAndroid) {
//     final intent = AndroidIntent(
//       action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
//       flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
//     );
//     await intent.launch();
//   }
// }


// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   NotificationService().showFirebaseNotification(message);
// }

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  void initState() {
    super.initState();
    // requestExactAlarmPermission();
    _setupFCM();
  }

  void _setupFCM() async {
    await FirebaseMessaging.instance.requestPermission();

    FirebaseMessaging.instance.getToken().then((token) {
      print('FCM Token: $token');
    });

    // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    //   NotificationService().showFirebaseNotification(message);
    // });
    //
    // FirebaseMessaging.instance.getInitialMessage().then((message) {
    //   if (message != null) {
    //     NotificationService().showFirebaseNotification(message);
    //   }
    // });
    //
    // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    //   NotificationService().showFirebaseNotification(message);
    // });
  }


  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      translations: AppTranslations(),
      // locale: const Locale('mr', 'IN'),
      // locale: const Locale('hi', 'US'),
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      // localizationsDelegates: const [
      //   AppLocalizations.delegate,
      //   GlobalMaterialLocalizations.delegate,
      //   GlobalWidgetsLocalizations.delegate,
      //   GlobalCupertinoLocalizations.delegate,
      // ],
      // supportedLocales: AppLocalizations.supportedLocales,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return StreamBuilder(
            stream: authProvider.authStateChanges,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              } else if (snapshot.hasData) {
                // ✅ Use redirector instead of returning the actual TabBarPage here
                return const RedirectToTabBarPage();
              } else {
                return const LoginPage();
              }
            },
          );
        },
      ),
    );
  }
}


class RedirectToTabBarPage extends StatefulWidget {
  const RedirectToTabBarPage({super.key});

  @override
  State<RedirectToTabBarPage> createState() => _RedirectToTabBarPageState();
}

class _RedirectToTabBarPageState extends State<RedirectToTabBarPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => TabBarPage(selectedIndex: 0)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body:
      Center(child: CircularProgressIndicator()),
    );
  }
}


