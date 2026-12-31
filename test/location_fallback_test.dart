import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:true_chit/services/app_session_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppSessionService.resetForTesting();
  });

  test('AppSessionService falls back to default lt/ln (11, 11) when location is unavailable', () async {
    SharedPreferences.setMockInitialValues({});

    await AppSessionService.initializeBasicDefaults();
    expect(await AppSessionService.getLt(), AppSessionService.defaultLt);
    expect(await AppSessionService.getLn(), AppSessionService.defaultLn);

    final location = await AppSessionService.getLocationOrDefault();
    expect(location['lt'], '11');
    expect(location['ln'], '11');
  });

  test('AppSessionService preserves valid cached coordinates', () async {
    SharedPreferences.setMockInitialValues({
      AppSessionService.keyLt: '12.9716',
      AppSessionService.keyLn: '77.5946',
    });

    final location = await AppSessionService.getLocationOrDefault();
    expect(location['lt'], '12.9716');
    expect(location['ln'], '77.5946');
  });

  test('AppSessionService truncates oversized device_id and provides default app version', () async {
    SharedPreferences.setMockInitialValues({
      AppSessionService.keyDeviceId:
          'Mozilla/5.0 (Linux; Android 14; SM-A556B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Mobile Safari/537.36',
    });

    final deviceId = await AppSessionService.getDeviceId();
    expect(deviceId.isNotEmpty, isTrue);
    expect(deviceId.length, lessThanOrEqualTo(AppSessionService.maxDeviceIdLength));

    final version = await AppSessionService.getAppVersion();
    expect(version, AppSessionService.defaultAppVersion);
  });
}
