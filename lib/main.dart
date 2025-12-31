import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/to_call/presentation/bloc/to_call_bloc.dart';
import 'features/to_buy/presentation/bloc/to_buy_bloc.dart';
import 'features/to_sell/presentation/bloc/to_sell_bloc.dart';
import 'features/sync/presentation/bloc/sync_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<ToCallBloc>()),
        BlocProvider(create: (_) => di.sl<ToBuyBloc>()),
        BlocProvider(create: (_) => di.sl<ToSellBloc>()),
        BlocProvider(create: (_) => di.sl<SyncBloc>()),
        BlocProvider(create: (_) => di.sl<HomeBloc>()),
      ],
      child: MaterialApp(
        title: 'Joblogic Todo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomePage(),
      ),
    );
  }
}
