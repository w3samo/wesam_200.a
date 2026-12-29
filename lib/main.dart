import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tenders_platform/app_router.dart';
import 'package:tenders_platform/core/api/api_client.dart';
import 'package:tenders_platform/core/localization/app_localizations.dart';
import 'package:tenders_platform/core/localization/locale_cubit.dart';
import 'package:tenders_platform/core/services/chat_service.dart';
import 'package:tenders_platform/core/utils/storage.dart';
import 'package:tenders_platform/features/admin/services/admin_service.dart';
import 'package:tenders_platform/features/bids/viewmodels/bids_viewmodel.dart';
import 'package:tenders_platform/features/admin/viewmodels/admin_dashboard_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ScreenUtil.ensureScreenSize();
  await Storage().init();
  ApiClient().init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandBlue = Color(0xFF0F5392);

    return ScreenUtilInit(
      designSize: const Size(360, 800),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider<AdminService>(create: (_) => AdminService()),
            ChangeNotifierProvider<ChatService>(create: (_) => ChatService()),
            BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
            ChangeNotifierProvider<BidsViewModel>(
                create: (_) => BidsViewModel()),

            // الحل
            ChangeNotifierProvider<AdminDashboardViewModel>(
              create: (_) => AdminDashboardViewModel(),
            ),
          ],
          child: BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp.router(
                title: 'BridgeHub',
                debugShowCheckedModeBanner: false,
                builder: (context, routedChild) {
                  return _AppResponsiveShell(child: routedChild);
                },
                locale: locale,
                supportedLocales: const [Locale('ar'), Locale('en')],
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                localeResolutionCallback: (locale, supportedLocales) {
                  if (locale == null) return const Locale('ar');
                  for (final supportedLocale in supportedLocales) {
                    if (supportedLocale.languageCode == locale.languageCode) {
                      return supportedLocale;
                    }
                  }
                  return const Locale('ar');
                },
                theme: ThemeData(
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: brandBlue,
                    primary: brandBlue,
                  ),
                  primaryColor: brandBlue,
                  primaryColorDark: brandBlue,
                  primaryColorLight: brandBlue,
                  visualDensity: VisualDensity.adaptivePlatformDensity,
                  fontFamily: 'Cairo',
                  useMaterial3: true,
                  scaffoldBackgroundColor: const Color(0xFFF3F7FC),
                  appBarTheme: AppBarTheme(
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.white,
                    elevation: 0,
                    centerTitle: locale.languageCode != 'ar',
                    titleTextStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  inputDecorationTheme: InputDecorationTheme(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: brandBlue),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    alignLabelWithHint: true,
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandBlue,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      textStyle: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  outlinedButtonTheme: OutlinedButtonThemeData(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: const BorderSide(color: brandBlue),
                      textStyle: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  textTheme: const TextTheme(
                    bodyLarge: TextStyle(fontFamily: 'Cairo', fontSize: 16),
                    bodyMedium: TextStyle(fontFamily: 'Cairo', fontSize: 14),
                    titleLarge: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ).apply(
                    displayColor: Colors.black,
                    bodyColor: Colors.black,
                  ),
                ),
                routerConfig: AppRouter.router,
              );
            },
          ),
        );
      },
    );
  }
}

class _AppResponsiveShell extends StatelessWidget {
  final Widget? child;

  const _AppResponsiveShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const _AppScrollBehavior(),
      child: ColoredBox(
        color: const Color(0xFFF3F7FC),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}
