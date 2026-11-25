# Eghtanem (اغتنم): notes for agents

Flutter app, package `egtanem_application`, Android/iOS app ID `com.eghtanem.app`.

## Build flavors (already set up, no need to re-explore)

There are 2 flavors:

| Flavor    | API origin                                         | Android app label |
|-----------|----------------------------------------------------|-------------------|
| `staging` | `https://test.eghtanem.com` (fixed)                | اغتنم تست          |
| `prod`    | Firebase Remote Config `api_base_url`, default `http://eghtanem.com/` | اغتنم |

- The test flavor is named **`staging`, not `test`**: Android Gradle rejects flavor names that start with `test`.
- Every Android command must pass `--flavor`:
  - `flutter run --flavor staging`
  - `flutter run --flavor prod`
  - `flutter build appbundle --flavor prod --release`
- VS Code launch configs for both flavors are in `.vscode/launch.json`.

### Where it lives
- `lib/core/config/flavor_config.dart`: `FlavorConfig` reads the flavor from Flutter's `appFlavor`, falling back to `--dart-define=FLAVOR=...`; unknown means `prod`. The test URL constant is defined here.
- `lib/core/services/remote_config_service.dart`: `apiBaseUrl` priority is `--dart-define=API_BASE_URL` > flavor fixed URL (staging) > Remote Config/default (prod).
- `lib/core/constants/api_endpoints.dart` and Dio (`lib/core/utilities/injection.dart`) both read `RemoteConfigService.apiBaseUrl`. Don't hardcode URLs elsewhere.
- `android/app/build.gradle`: `productFlavors { staging, prod }` with dimension `env`. Each sets `resValue string app_name`, and `AndroidManifest.xml` uses `@string/app_name`.

### Known limitations
- Both flavors share the applicationId `com.eghtanem.app`, so they replace each other on a device. Adding `applicationIdSuffix` needs a matching Android app in Firebase project `eghtanem-mobile` and a new `google-services.json`; otherwise the build fails.
- iOS has no Xcode schemes or flavors. On iOS, use `--dart-define=FLAVOR=staging` to hit the test server; without it, the app uses prod.
