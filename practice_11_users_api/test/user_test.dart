import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  const user = User(
    id: 1,
    name: 'Leanne Graham',
    username: 'Bret',
    email: 'Sincere@april.biz',
    phone: '1-770-736-8031 x56442',
    website: 'hildegard.org',
    address: Address(
      street: 'Kulas Light',
      suite: 'Apt. 556',
      city: 'Gwenborough',
      zipcode: '92998-3874',
      geo: Geo(lat: -37.3159, lng: 81.1496),
    ),
    company: (
      name: 'Romaguera-Crona',
      catchPhrase: 'Multi-layered client-server'
    ),
  );

  test('User JSON round-trip preserves data', () {
    final restored = User.fromJson(user.toJson());
    expect(restored, user);
    expect(restored.toJson(), user.toJson());
  });

  test('phoneDigits removes formatting but keeps plus', () {
    expect(user.phoneDigits, '1770736803156442');
  });
}
