import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lenflix/services/watchlist_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Mi lista agrega y elimina títulos de forma persistente', () async {
    final store = WatchlistStore();
    await store.toggle('bbb');
    expect(await store.load(), contains('bbb'));
    await store.toggle('bbb');
    expect(await store.load(), isNot(contains('bbb')));
  });

  test('el progreso de reproducción se guarda y se recupera', () async {
    final store = WatchlistStore();
    await store.saveProgress('bbb', 42000);
    expect(await store.getProgress('bbb'), 42000);
  });
}
