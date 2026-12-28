import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/data/repositories/discover_repository.dart';
import 'package:itinera/data/repositories/firebase_auth_repository.dart';
import 'package:itinera/data/repositories/firestore_trip_repository.dart';
import 'package:itinera/data/services/serpapi_service.dart';
import 'package:itinera/login/sign_up.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart';
import 'package:itinera/viewmodels/profile_viewmodel.dart';
import 'package:itinera/viewmodels/trip_viewmodel.dart';
import 'package:itinera/views/main/main_shell.dart';
import 'package:provider/provider.dart';
import 'package:itinera/data/repositories/cloudinary_photo_repository.dart';
import 'package:itinera/data/services/image_upload_service.dart';
import 'firebase_options.dart';
import 'package:itinera/views/welcome_page.dart';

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
    // Discover does not depend on the user, so it stays at the top.
    return ChangeNotifierProvider(
      create: (_) => DiscoverViewModel(
        DiscoverRepository(SerpApiService()),
      )..loadHotels(),
      child: StreamBuilder<User?>(
        // Emits a new value every time the user logs in or out.
        stream: FirebaseAuth.instance.authStateChanges(),
        initialData: FirebaseAuth.instance.currentUser,
        builder: (context, snapshot) {
          final user = snapshot.data; // null = nobody is logged in

          final app = MaterialApp(
            title: 'Itinera',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: AppColors.primary,
              useMaterial3: true,
            ),
           home: user == null ? const WelcomePage() : const MainShell(),
          );

          if (user == null) return app;

          // Logged in: everything below belongs to this user.
          return MultiProvider(
            key: ValueKey(user.uid), // a different user gets fresh ViewModels
            providers: [
              ChangeNotifierProvider(
                create: (_) => TripViewModel(
                  FirestoreTripRepository(userId: user.uid),
                )..start(),
              ),
              ChangeNotifierProvider(
                create: (_) => ProfileViewModel(
                  FirebaseAuthRepository(),
                  CloudinaryPhotoRepository(ImageUploadService()),
                ),
              ),
            ],
            child: app,
          );
        },
      ),
    );
  }
}