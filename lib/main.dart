import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/cart_bloc.dart';
import 'cubits/auth_cubit.dart';
import 'models/season.dart';
import 'providers/cart_provider.dart';
import 'providers/shelf_provider.dart';
import 'services/local_storage.dart';
import 'screens/book_link_screen.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';

/// SharedPreferences key of the Dark Mode switch (Lab 11).
const String darkModeKey = 'app_theme_dark_mode';

Future<void> main() async {
  // Needed because we use a plugin (SharedPreferences) before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Loaded BEFORE the first frame, so the app starts with the saved theme.
  final prefs = await SharedPreferences.getInstance();

  final isDark = prefs.getBool(darkModeKey) ?? false;
  runApp(AutumnPagesApp(prefs: prefs, initialDarkMode: isDark));
}

/// Root widget. It keeps the selected season and the dark mode flag because
/// both change the theme of the whole app, including screens opened with
/// Navigator.push. Autumn is the default season.
class AutumnPagesApp extends StatefulWidget {
  const AutumnPagesApp({super.key, required this.prefs, this.initialDarkMode});

  final SharedPreferences prefs;
  final bool? initialDarkMode;

  @override
  State<AutumnPagesApp> createState() => _AutumnPagesAppState();
}

class _AutumnPagesAppState extends State<AutumnPagesApp> {
  Season _season = Season.autumn;
  late bool _isDark;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _isDark = widget.initialDarkMode ?? widget.prefs.getBool(darkModeKey) ?? false;
    final initial = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    if (initial != '/') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _navigator.currentState?.pushNamed(initial);
      });
    }
  }

  void _selectSeason(Season season) => setState(() => _season = season);

  /// The theme changes at once; the value is saved so it survives a restart.
  Future<void> _setDarkMode(bool value) async {
    setState(() => _isDark = value);
    await widget.prefs.setBool(darkModeKey, value);
  }

  Route<void> _linkRoute(RouteSettings settings) => MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => BookLinkScreen(location: settings.name ?? '', isDark: _isDark),
  );

  Widget _shell() => AppShell(
    season: _season,
    onSeasonChanged: _selectSeason,
    prefs: widget.prefs,
    isDarkMode: _isDark,
    onDarkModeChanged: _setDarkMode,
  );

  @override
  Widget build(BuildContext context) {
    // LW9: CartProvider (the one real cart).
    // LW12: CartBloc (works on top of the same CartProvider) and AuthCubit.
    // They are created ABOVE MaterialApp, so every screen, including pushed
    // ones, can use them.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider(
            storage: LocalStorage(widget.prefs))),
        ChangeNotifierProvider(create: (_) => ShelfProvider(
            LocalStorage(widget.prefs))),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => CartBloc(context.read<CartProvider>())),
          BlocProvider(create: (_) => AuthCubit()),
        ],
        child: MaterialApp(
          title: 'Autumn Pages',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.forSeason(_season, dark: _isDark),
          onGenerateRoute: _linkRoute,
          navigatorKey: _navigator,
          initialRoute: '/',
          home: _shell(),
        ),
      ),
    );
  }
}
