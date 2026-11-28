import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'labs/lab12/auth/auth_cubit.dart';
import 'labs/lab12/cart/cart_bloc.dart';
import 'services/storage_service.dart';
import 'shop/app_state.dart';
import 'shop/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.init();
  runApp(VaultApp(storage: storage));
}

class VaultApp extends StatefulWidget {
  const VaultApp({super.key, required this.storage});

  final StorageService storage;

  @override
  State<VaultApp> createState() => _VaultAppState();
}

class _VaultAppState extends State<VaultApp> {
  late final _app = AppState(widget.storage);

  @override
  void dispose() {
    _app.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => CartBloc()),
      ],
      child: AppScope(
        state: _app,
        child: ListenableBuilder(
          listenable: _app,
          builder: (context, _) => MaterialApp(
            title: 'Cartly',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: _app.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const MainShell(),
          ),
        ),
      ),
    );
  }
}
