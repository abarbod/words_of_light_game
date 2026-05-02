import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:words_of_light_game/game/themes/theme_model.dart';

part 'theme_provider.g.dart';

@Riverpod(keepAlive: true)
class ActiveTheme extends _$ActiveTheme {
  @override
  ThemeModel build() => ThemeCatalog.zellige;

  void select(ThemeId id) {
    state = ThemeCatalog.byId(id);
  }
}
