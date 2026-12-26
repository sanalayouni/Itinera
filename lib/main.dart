import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/data/repositories/discover_repository.dart';
import 'package:itinera/data/repositories/firestore_trip_repository.dart';
import 'package:itinera/data/services/serpapi_service.dart';
import 'package:itinera/login/sign_up.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart';
import 'package:itinera/viewmodels/trip_viewmodel.dart';
import 'package:itinera/views/main/main_shell.dart';
import 'package:provider/provider.dart';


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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DiscoverViewModel(
            DiscoverRepository(SerpApiService()),
          )..loadHotels(),
        ),
        ChangeNotifierProvider(
          // 'dev-user' is temporary: it becomes the logged-in user's uid
          // when we build authentication.
          create: (_) => TripViewModel(
            FirestoreTripRepository(userId: 'dev-user'),
          )..start(),
        ),
      ],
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