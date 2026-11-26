import 'package:flutter/foundation.dart';

/// Which design language NRC widgets render with.
enum MmNrcPlatform {
  /// Follow the app's target platform: Cupertino on iOS and macOS, Material
  /// everywhere else.
  ///
  /// The platform is read from `Theme.of(context).platform`, which follows
  /// `ThemeData.platform` and `debugDefaultTargetPlatformOverride`, so it
  /// can be overridden in apps and widget tests.
  auto,

  /// Always render Material 3 widgets.
  material,

  /// Always render Cupertino widgets.
  cupertino;

  /// Resolves [auto] for [platform]; [material] and [cupertino] are
  /// returned unchanged. Never returns [auto].
  MmNrcPlatform resolve(TargetPlatform platform) => switch (this) {
    auto => switch (platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => cupertino,
      _ => material,
    },
    _ => this,
  };
}
