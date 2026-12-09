import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotifyapp/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spotifyapp/screens/auth/blocs/sign_in_bloc/sign_in_bloc.dart';
import 'package:spotifyapp/screens/auth/views/welcome_screen.dart';
import 'package:spotifyapp/screens/home/views/home_screen.dart';
import 'package:spotifyapp/screens/home/views/lifeguard_home_screen.dart';

class MyAppView extends StatelessWidget {
  const MyAppView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soswim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF052752),
          onSurface: Colors.white,
          primary: Color(0xFF00B4D8),
          onPrimary: Color(0xFF031D3E),
          secondary: Color(0xFF0A4D8C),
          tertiary: Color(0xFF48CAE4),
        ),
      ),
      home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: (context, state) {
          if (state.status == AuthenticationStatus.authenticated) {
            final isLifeguard = state.user?.isLifeguard ?? false;
            return BlocProvider<SignInBloc>(
              key: ValueKey(isLifeguard ? 'lifeguard-home' : 'swimmer-home'),
              create: (context) => SignInBloc(
                context.read<AuthenticationBloc>().userRepository,
              ),
              child: isLifeguard
                  ? const LifeguardHomeScreen()
                  : const HomeScreen(),
            );
          } else {
            return const WelcomeScreen();
          }
        },
      ),
    );
  }
}