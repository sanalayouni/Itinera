import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/repositories/firestore_trip_repository.dart';
import 'package:itinera/firebase_options.dart';

Trip _makeTrip(String name, {String id = ''}) => Trip(
      id: id,
      name: name,
      destination: 'Santorini, Greece',
      startLocation: 'London, UK',
      departureDate: DateTime(2027, 6, 12),
      returnDate: DateTime(2027, 6, 17),
      travelers: 2,
      budget: 2400,
      currency: 'USD',
      preferences: ['Nature', 'Culture'],
    );

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // The test does not run main(), so it initializes Firebase itself.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  });

  testWidgets('CRUD on a trip works against the real Firestore',
      (tester) async {
    const wait = Duration(seconds: 10);
    final repo = FirestoreTripRepository(userId: 'integration-test-user');
    final name = 'Integration test ${DateTime.now().millisecondsSinceEpoch}';

    // CREATE
    await repo.addTrip(_makeTrip(name)).timeout(wait);

    // READ
    var trips = await repo.watchTrips().first.timeout(wait);
    final created = trips.firstWhere((t) => t.name == name);
    expect(created.destination, 'Santorini, Greece');
    expect(created.preferences, ['Nature', 'Culture']);
    expect(created.id, isNotEmpty);

    // UPDATE
    await repo
        .updateTrip(_makeTrip('$name edited', id: created.id))
        .timeout(wait);
    trips = await repo.watchTrips().first.timeout(wait);
    expect(trips.any((t) => t.name == '$name edited'), isTrue);

    // DELETE
    await repo.deleteTrip(created.id).timeout(wait);
    trips = await repo.watchTrips().first.timeout(wait);
    expect(trips.any((t) => t.id == created.id), isFalse);
  });
}