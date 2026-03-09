import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:renew/services/influx_services.dart';
import 'package:renew/services/telemetry_service.dart';
import 'package:renew/services/stratergy_service.dart';
import 'splash_screen.dart';
import 'services/map_service.dart';
import 'services/voice_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TeamRenewApp());
}

class TeamRenewApp extends StatelessWidget {
  const TeamRenewApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => InfluxService()),
        Provider(create: (_) => MapService()),
        Provider(create: (_) => StrategyService()),
        ChangeNotifierProvider(create: (_) => TelemetryService.instance),
        Provider(
      create: (context) => VoiceService(
        strategyService: context.read<StrategyService>(),
        telemetryService: context.read<TelemetryService>(),
      ),
    ),
      ],
      child: MaterialApp(
        title: 'Team ReNew - Driver Display',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          primaryColor: const Color(0xFF00FF00),
          scaffoldBackgroundColor: Colors.black,
          appBarTheme: const AppBarTheme(backgroundColor: Colors.black, elevation: 0),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: Colors.white),
            bodyMedium: TextStyle(color: Colors.white),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}