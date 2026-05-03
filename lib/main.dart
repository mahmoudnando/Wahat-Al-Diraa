import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';

import 'core/routes/app_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/reservations/presentation/cubit/reservation_cubit.dart';
import 'features/reservations/data/repositories/reservation_repository_impl.dart';
import 'features/users/presentation/cubit/user_cubit.dart';
import 'features/users/data/repositories/user_repository_impl.dart';
import 'features/finance/presentation/cubit/finance_cubit.dart';
import 'features/finance/data/repositories/finance_repository_impl.dart';
import 'core/network/dio_factory.dart';
import 'core/network/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = await DioFactory.getDio();
  final apiClient = ApiClient(dio);
  await ThemeController.instance.load();

  runApp(WahatAlDiraaApp(apiClient: apiClient));
}

class WahatAlDiraaApp extends StatelessWidget {
  final ApiClient apiClient;

  const WahatAlDiraaApp({super.key, required this.apiClient});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => AuthCubit(AuthRepositoryImpl(apiClient)),
        ),
        BlocProvider<ReservationCubit>(
          create: (context) =>
              ReservationCubit(ReservationRepositoryImpl(apiClient)),
        ),
        BlocProvider<UserCubit>(
          create: (context) => UserCubit(UserRepositoryImpl(apiClient)),
        ),
        BlocProvider<FinanceCubit>(
          create: (context) => FinanceCubit(FinanceRepositoryImpl(apiClient)),
        ),
      ],
      child: AnimatedBuilder(
        animation: ThemeController.instance,
        builder: (context, _) => MaterialApp.router(
          title: 'واحة الدرعية',
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar', 'SA'), // Arabic
          ],
          locale: const Locale('ar', 'SA'),
          theme: AppTheme.lightTheme(context),
          darkTheme: AppTheme.darkTheme(context),
          themeMode: ThemeController.instance.themeMode,
        ),
      ),
    );
  }
}
