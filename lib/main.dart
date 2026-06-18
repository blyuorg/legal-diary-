import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'providers/auth_provider.dart' as ap;
import 'providers/client_provider.dart';
import 'providers/case_provider.dart';
import 'providers/hearing_provider.dart';
import 'providers/document_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/client_meeting_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
  await NotificationService().init();

  final themeProvider = ThemeProvider();
  await themeProvider.init();

  runApp(LegalDiaryApp(themeProvider: themeProvider));
}

class LegalDiaryApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  const LegalDiaryApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => ap.AuthProvider()),
        ChangeNotifierProvider(create: (_) => ClientProvider()),
        ChangeNotifierProvider(create: (_) => CaseProvider()),
        ChangeNotifierProvider(create: (_) => HearingProvider()),
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ClientMeetingProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: 'LegalDiary',
          theme: AppTheme.theme,
          darkTheme: AppTheme.darkTheme,
          themeMode: theme.mode,
          debugShowCheckedModeBanner: false,
          home: const _AppRoot(),
        ),
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _bootstrapped = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<ap.AuthProvider>();

    if (auth.status == ap.AuthStatus.unknown) {
      return const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    if (auth.status == ap.AuthStatus.unauthenticated) {
      _bootstrapped = false;
      return const LoginScreen();
    }

    if (!_bootstrapped) {
      _bootstrapped = true;
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _bootstrap(auth.uid));
    }

    return const DashboardScreen();
  }

  Future<void> _bootstrap(String uid) async {
    final clientProv = context.read<ClientProvider>();
    final caseProv = context.read<CaseProvider>();
    final hearingProv = context.read<HearingProvider>();
    final profileProv = context.read<ProfileProvider>();
    final meetingProv = context.read<ClientMeetingProvider>();

    clientProv.listenToClients(uid);
    caseProv.listenToAllCases(uid);
    hearingProv.listenToHearings(uid);
    profileProv.listen(uid);
    meetingProv.listen(uid);
  }
}
