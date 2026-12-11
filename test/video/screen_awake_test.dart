import 'package:egtanem_application/features/video/presentation/utils/screen_awake.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingDriver implements ScreenAwakeDriver {
  final List<String> calls = <String>[];
  bool fail = false;

  @override
  Future<void> enable() async {
    if (fail) throw PlatformException(code: 'nope');
    calls.add('enable');
  }

  @override
  Future<void> disable() async {
    if (fail) throw PlatformException(code: 'nope');
    calls.add('disable');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingDriver driver;

  setUp(() {
    driver = _RecordingDriver();
    ScreenAwake.resetForTest(driver);
  });

  test('holding turns the screen on, letting go turns it off', () async {
    await ScreenAwake.acquire('card-a');
    expect(driver.calls, ['enable']);

    await ScreenAwake.release('card-a');
    expect(driver.calls, ['enable', 'disable']);
  });

  test('two cards holding it do not fight over the flag', () async {
    await ScreenAwake.acquire('card-a');
    await ScreenAwake.acquire('card-b');

    // The second holder did not re-enable, because it was already on.
    expect(driver.calls, ['enable']);

    await ScreenAwake.release('card-a');
    expect(driver.calls, ['enable'], reason: 'card-b still needs the screen on');

    await ScreenAwake.release('card-b');
    expect(driver.calls, ['enable', 'disable']);
  });

  test('releasing a card that never held it does nothing', () async {
    await ScreenAwake.release('card-a');

    expect(driver.calls, isEmpty);
  });

  test('a platform that refuses the request never throws', () async {
    driver.fail = true;

    await ScreenAwake.acquire('card-a');
    await ScreenAwake.release('card-a');

    expect(ScreenAwake.isHeld, isFalse);
  });

  test('the platform driver sends the expected channel calls', () async {
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(PlatformScreenAwakeDriver.channel,
            (MethodCall call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PlatformScreenAwakeDriver.channel, null);
    });

    const ScreenAwakeDriver platform = PlatformScreenAwakeDriver();
    await platform.enable();
    await platform.disable();

    expect(calls, ['enable', 'disable']);
  });
}
