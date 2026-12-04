import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

import 'data/bely_repository.dart';
import 'logic/bely_cubits.dart';
import 'ui/screens.dart';
import 'ui/theme.dart';

class BelyApp extends StatelessWidget {
  const BelyApp({super.key, required this.configured});
  final bool configured;

  @override
  Widget build(BuildContext context) {
    if (!configured) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: BelyTheme.light,
        home: const SetupScreen(),
      );
    }
    final client = Supabase.instance.client;
    final repository = BelyRepository(client);
    return MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: repository)],
      child: MaterialApp(
        title: 'Bely',
        debugShowCheckedModeBanner: false,
        theme: BelyTheme.light,
        home: BlocProvider(
          create: (_) => AuthCubit(repository)..restoreSession(),
          child: const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.loading) return const SplashScreen();
        if (state.user == null) return const AuthScreen();
        if (state.profile == null) return ProfileSetupScreen(initialName: state.user?.userMetadata?['full_name'] as String? ?? '', initialRole: state.user?.userMetadata?['role'] as String? ?? 'client');
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => DiscoveryCubit(context.read<BelyRepository>())..load()),
            BlocProvider(create: (_) => AppointmentsCubit(context.read<BelyRepository>(), state.profile!)..load()),
            BlocProvider(create: (_) => SalonCubit(context.read<BelyRepository>(), state.profile!)..load()),
          ],
          child: HomeShell(profile: state.profile!),
        );
      },
    );
  }
}
