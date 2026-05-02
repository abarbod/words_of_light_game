// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ActiveTheme)
final activeThemeProvider = ActiveThemeProvider._();

final class ActiveThemeProvider
    extends $NotifierProvider<ActiveTheme, ThemeModel> {
  ActiveThemeProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'activeThemeProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$activeThemeHash();

  @$internal
  @override
  ActiveTheme create() => ActiveTheme();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeModel value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeModel>(value),
    );
  }
}

String _$activeThemeHash() => r'112398c0d4210e86740e60c7e7e9c06255a482c1';

abstract class _$ActiveTheme extends $Notifier<ThemeModel> {
  ThemeModel build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ThemeModel, ThemeModel>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<ThemeModel, ThemeModel>, ThemeModel, Object?, Object?>;
    element.handleCreate(ref, build);
  }
}
