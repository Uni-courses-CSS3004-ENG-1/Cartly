import 'package:cartly/labs/lab13/models/diary_entry.dart';
import 'package:cartly/labs/lab13/services/location_service.dart';
import 'package:cartly/main.dart';
import 'package:cartly/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

class FakeGps extends GeolocatorPlatform {
  bool serviceOn = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission afterRequest = LocationPermission.whileInUse;

  @override
  Future<bool> isLocationServiceEnabled() async => serviceOn;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async => afterRequest;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    return Position(
      latitude: 43.238949,
      longitude: 76.889709,
      accuracy: 12.4,
      altitude: 850,
      altitudeAccuracy: 3,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
      timestamp: DateTime(2026, 11, 24, 14, 30, 15),
    );
  }
}

void main() {
  late FakeGps gps;

  setUp(() {
    gps = FakeGps();
    GeolocatorPlatform.instance = gps;
  });

  group('getCurrentPosition', () {
    test('returns the position when everything is allowed', () async {
      final position = await getCurrentPosition();
      expect(position.latitude, 43.238949);
      expect(position.accuracy, 12.4);
    });

    test('GPS turned off', () async {
      gps.serviceOn = false;
      await expectLater(
        getCurrentPosition(),
        throwsA(
          isA<LocationException>().having(
            (e) => e.problem,
            'problem',
            LocationProblem.serviceDisabled,
          ),
        ),
      );
    });

    test('asks for permission, user says no', () async {
      gps.permission = LocationPermission.denied;
      gps.afterRequest = LocationPermission.denied;
      await expectLater(
        getCurrentPosition(),
        throwsA(
          isA<LocationException>().having(
            (e) => e.problem,
            'problem',
            LocationProblem.denied,
          ),
        ),
      );
    });

    test("'Don't ask again' gives deniedForever", () async {
      gps.permission = LocationPermission.deniedForever;
      await expectLater(
        getCurrentPosition(),
        throwsA(
          isA<LocationException>().having(
            (e) => e.problem,
            'problem',
            LocationProblem.deniedForever,
          ),
        ),
      );
    });

    test('asks for permission, user says yes', () async {
      gps.permission = LocationPermission.denied;
      final position = await getCurrentPosition();
      expect(position.longitude, 76.889709);
    });
  });

  group('DiaryEntry', () {
    final entry = DiaryEntry(
      photoPath: '/old/container/diary_1.jpg',
      caption: 'Campus Quad',
      latitude: 43.238949,
      longitude: 76.889709,
      accuracy: 12.4,
      createdAt: DateTime(2026, 11, 24, 14, 30, 15),
    );

    test('JSON keeps only the file name, so a new folder still works', () {
      final json = entry.toJson();
      expect(json['photo'], 'diary_1.jpg');

      final back = DiaryEntry.fromJson(json, '/new/container');
      expect(back.photoPath, '/new/container/diary_1.jpg');
      expect(back.caption, 'Campus Quad');
      expect(back.createdAt, entry.createdAt);
    });

    test('formats coordinates and time', () {
      expect(entry.coordinates, '43.2389° N, 76.8897° E');
      expect(formatCoordinates(-33.86, -151.2), '33.8600° S, 151.2000° W');
      expect(formatTimestamp(entry.createdAt), '2026-11-24 14:30:15');
    });
  });

  testWidgets('Fetch GPS shows coordinates; Save needs a photo', (
    tester,
  ) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(VaultApp(storage: await StorageService.init()));
    await openLab(tester, 'lab13Tile');

    expect(find.text('No photo yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('fetchGpsButton')));
    await tester.pumpAndSettle();
    expect(find.text('43.238949'), findsOneWidget);
    expect(find.text('± 12.4 m'), findsOneWidget);

    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const Key('saveEntryButton')),
      200,
      scrollable: page,
    );
    final save = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('saveEntryButton')),
    );
    expect(save.onPressed, isNull);

    await tester.scrollUntilVisible(
      find.text('Diary Entries (0)'),
      200,
      scrollable: page,
    );
    expect(find.text('No entries yet.'), findsOneWidget);
  });

  testWidgets('GPS off shows a message with a Turn on button', (tester) async {
    usePhoneScreen(tester);
    gps.serviceOn = false;
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(VaultApp(storage: await StorageService.init()));
    await openLab(tester, 'lab13Tile');

    await tester.tap(find.byKey(const Key('fetchGpsButton')));
    await tester.pumpAndSettle();
    expect(find.text('GPS is turned off. Please enable it.'), findsOneWidget);
    expect(find.text('Turn on'), findsOneWidget);
  });
}
