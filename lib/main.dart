import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/data/repositories/discover_repository.dart';
import 'package:itinera/data/services/serpapi_service.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart';
import 'package:itinera/views/discover/discover_screen.dart';
import 'package:provider/provider.dart';
import 'package:itinera/views/main/main_shell.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ItineraApp());
}

class ItineraApp extends StatelessWidget {
  const ItineraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DiscoverViewModel(
        DiscoverRepository(SerpApiService()),
      )..loadHotels(),
      child: MaterialApp(
        title: 'Itinera',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: AppColors.primary,
          useMaterial3: true,
        ),
        home: const MainShell(),
      ),
    );
  }
}