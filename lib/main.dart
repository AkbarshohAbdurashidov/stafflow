import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexflow/core/injection_container.dart' as di;
import 'package:nexflow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:nexflow/features/auth/presentation/bloc/user_bloc.dart';
import 'package:nexflow/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:nexflow/features/finance/presentation/bloc/finance_bloc.dart';
import 'package:nexflow/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:nexflow/features/shifts/presentation/bloc/shift_bloc.dart';
import 'package:nexflow/features/auth/presentation/pages/login_screen.dart';
import 'package:nexflow/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:nexflow/features/splash/presentation/pages/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const StaffFlowApp());
}

class StaffFlowApp extends StatelessWidget {
  const StaffFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(repository: di.sl())..add(AuthCheckStarted()),
        ),
        BlocProvider(
          create: (_) => UserBloc(repository: di.sl()),
        ),
        BlocProvider(
          create: (_) => AttendanceBloc(
            repository: di.sl(),
            locationService: di.sl(),
          ),
        ),
        BlocProvider(
          create: (_) => FinanceBloc(repository: di.sl()),
        ),
        BlocProvider(
          create: (_) => NotificationBloc(repository: di.sl()),
        ),
        BlocProvider(
          create: (_) => ShiftBloc(repository: di.sl()),
        ),
      ],
      child: const AppContent(),
    );
  }
}

class AppContent extends StatelessWidget {
  const AppContent({super.key});

  @override
  Widget build(BuildContext context) {
    const localizationsDelegates = [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];
    const supportedLocales = [
      Locale('uz', 'UZ'),
      Locale('en', 'US'),
      Locale('ru', 'RU'),
    ];

    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.isInitializing != current.isInitializing ||
          previous.isAuthenticated != current.isAuthenticated,
      builder: (context, state) {
        final home = state.isInitializing
            ? const SplashScreen()
            : state.isAuthenticated
                ? const DashboardPage()
                : const LoginScreen();

        if (Platform.isIOS) {
          return CupertinoApp(
            title: 'StaffFlow',
            debugShowCheckedModeBanner: false,
            theme: const CupertinoThemeData(
              primaryColor: CupertinoColors.activeBlue,
              brightness: Brightness.light,
            ),
            localizationsDelegates: localizationsDelegates,
            supportedLocales: supportedLocales,
            builder: (context, child) => ScaffoldMessenger(child: child!),
            home: home,
          );
        }

        return MaterialApp(
          title: 'StaffFlow',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.indigo, brightness: Brightness.light),
          ),
          localizationsDelegates: localizationsDelegates,
          supportedLocales: supportedLocales,
          home: home,
        );
      },
    );
  }
}