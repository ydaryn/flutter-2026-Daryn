# Шпаргалка к защите ФИНАЛА — Wishly 1.1.0

> 20 минут на пару. 0–3: демо. 3–11: Дарын один за клавиатурой (задача из своей зоны + 2 вопроса о своих решениях + **1 вопрос о решении Жании**). 11–19: Жания так же. 19–20: «посаженный дефект» — владелец зоны находит, второй называет тест.
> Запуск на защите: `flutter run --dart-define=USE_FAKES=true`. Логин: **emilys / emilyspass**.

---

## 0. До защиты (по порядку)

1. **MockAPI** (см. `docs/backend.md`):
   - в ресурс `wishes` добавить поле `boardId` (String);
   - создать новый ресурс `boards`: `id` (Object ID), `name`, `emoji`, `createdAt`, `description` (все String), записей 0.
2. Проверка кода:
   ```bash
   flutter pub get
   dart fix --apply && dart format .
   flutter analyze        # No issues found!
   flutter test           # 92 теста
   ./tool/check_layers.sh # пусто
   ```
3. `flutter run -d emulator-5554 --dart-define=USE_FAKES=true` → пройти сценарий из раздела 2.
4. `flutter run -d emulator-5554 --dart-define-from-file=env/dev.json` → добавить wish с board, проверить на сайте MockAPI.
5. Релиз 1.1.0 (версия уже поднята в pubspec):
   ```bash
   flutter build apk --release --split-per-abi --obfuscate \
     --split-debug-info=build/symbols/1.1.0+3 --dart-define-from-file=env/prod.json
   ~/Library/Android/sdk/platform-tools/adb uninstall kz.daryn.wishlist
   ~/Library/Android/sdk/platform-tools/adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```
   About → `1.1.0 (3) · release · prod` → скриншот в `docs/screenshot_about_release.png`.
6. 4 скриншота в `docs/screenshots/` (catalogue, wishlist, deals, compare) и запись экрана основного сценария на 2 минуты (`docs/main_flow.mp4`).

---

## 1. Что нового в финале по сравнению с Lab 2

| Что | Требование | Чьё |
|---|---|---|
| **Compare** — новая фича | F6 (второй экран с 600 px) | Дарын |
| **Deals** — новая фича, соединение wish + product | F5 | Дарын |
| Infinite scroll каталога | F4 | Дарын |
| 401 → логин (`onUnauthorized` в ApiClient) | F3 | Дарын (core/api) |
| **Boards** — новая фича, второй CRUD | F1, F7 | Жания |
| Onboarding при первом запуске | F2 | Жания |
| AuthGate — единственное место, где выход ведёт на логин | F3 | Жания |
| Офлайн-вид: список + баннер | F9 | Жания |
| 404 → «It's gone» + Go back | F10 | Жания / общий `ErrorView` |
| Фильтр-чипы по статусу | пул, задача 4 | Жания |

---

## 2. Демо — 3 минуты (каждый показывает своё)

**Жания:** onboarding (3 слайда) → логин (неверный пароль → «Invalid credentials», потом верный) → вишлист: чипы фильтра → открыть wish, поменять Board, Save → Boards: создать «Gifts 🎁», показать счётчики → удалить с подтверждением → Settings → Debug: simulate 401 → сразу экран логина «Session expired».

**Дарын:** каталог: поиск, категория, прокрутка вниз (подгружаются ещё страницы, полоска внизу) → товар → ⇄ Compare для 2–3 товаров → экран Compare (повернуть эмулятор → таблица) → Deals: «Buy now ✓», «$X to go», сводка сверху → About.

---

## 3. Карта: где что лежит (строки примерные)

### Дарын
| Что | Файл | Где |
|---|---|---|
| 401-хук | `lib/core/api/api_client.dart` | поле `onUnauthorized` ~42, вызов в `_check` ~165 |
| Подключение хука | `lib/main.dart` | ~75 `api.onUnauthorized = … sessionExpired()` |
| Пагинация: состояние | `features/catalogue/state/catalogue_notifier.dart` | `hasMore` ~49, `loadMore()` ~80 |
| Пагинация: запрос | `features/catalogue/data/http_product_repository.dart` | `search(… skip)`, `_fetch` (`limit`, `skip`, `total`) |
| Пагинация: прокрутка | `features/catalogue/widgets/product_grid.dart` | `_onScroll` ~26 (`extentAfter < 400`) |
| Полоска загрузки / ошибка страницы | `features/catalogue/widgets/page_footer.dart` | |
| Фейки на 50 товаров | `features/catalogue/data/fake_products.dart` | `fakeCatalogue` |
| Compare: модель | `features/compare/models/comparison.dart` | `rows` ~27, `_best` ~63, `cheapest`, `max = 3` |
| Compare: хранение | `features/compare/data/file_compare_repository.dart` | `compare.json` в documents |
| Compare: состояние | `features/compare/state/compare_notifier.dart` | `toggle` (false, если уже 3) |
| Compare: экран | `features/compare/screens/compare_screen.dart` | `breakpoint = 600` ~16, `LayoutBuilder` ~61 |
| Compare: таблица / карточки | `widgets/compare_table.dart` / `widgets/compare_list.dart` | |
| Deals: соединение | `features/deals/models/deal.dart` | `reached` ~24, `gap` ~27, `join()` ~49 |
| Deals: итоги | `features/deals/models/deals_summary.dart` | `readyCount`, `savedSoFar`, `stillToGo` |
| Deals: загрузка двух ресурсов | `features/deals/data/joined_deals_repository.dart` | `load()` ~20, 404 товара → `null` |
| Deals: экран | `features/deals/screens/deals_screen.dart` | |
| Кнопки в AppBar каталога | `catalogue_screen.dart` | `CompareButton`, `WishlistBadgeButton` (оба через `select`) |
| 404 в товаре | `product_detail_screen.dart` | `_gone`, `on NotFoundException` |

### Жания
| Что | Файл | Где |
|---|---|---|
| Onboarding | `features/account/screens/onboarding_screen.dart` | `_finish()` ~52 → флаг в prefs |
| Флаг onboarding | `features/account/state/settings_notifier.dart` | `onboardingKey`, `setOnboardingDone` |
| Первый экран | `lib/app.dart` | `_firstRoute` ~40 |
| AuthGate | `features/account/widgets/auth_gate.dart` | `_onAuthChanged` ~40 |
| Подключение AuthGate | `lib/app.dart` | `builder:` ~88 (+ `onSignedOut` сбрасывает вишлист и boards) |
| Истёкшая сессия | `features/account/state/auth_notifier.dart` | `sessionExpired()` ~58, `expired` |
| Выход с подтверждением + debug 401 | `features/account/screens/settings_screen.dart` | `_signOut`, `_debugTiles` |
| Boards: модель | `features/boards/models/board.dart` | `countWishes()` ~63 (соединение) |
| Boards: CRUD | `features/boards/data/http_board_repository.dart` | `/boards` |
| Boards: состояние | `features/boards/state/boards_notifier.dart` | `nameTaken` ~42 (правило), `create`, `delete` |
| Boards: экраны | `screens/boards_screen.dart`, `screens/board_detail_screen.dart` | |
| Форма board | `features/boards/widgets/board_form_dialog.dart` | сохраняет сама, `BusyButton` |
| Поле `boardId` | `features/wishlist/models/wish.dart` | `read<String?>('boardId')` |
| Выбор board в форме | `features/wishlist/screens/wish_form_screen.dart` | `DropdownButtonFormField<String?>` |
| Фильтр | `features/wishlist/state/wishlist_notifier.dart` | `setFilter` ~41, `filtered()` ~49 |
| 404 при сохранении | `wishlist_notifier.dart` `update()` ~94 + `wish_form_screen.dart` (`on NotFoundException`) | |
| Офлайн-баннер | `lib/core/ui/error_banner.dart` + `wishlist_screen.dart` (`if (error != null && model.count > 0)`) | |
| Чипы | `features/wishlist/widgets/status_chips.dart` | |

---

## 4. Пул задач — что делать в СВОЕЙ зоне

| # | Задача | Дарын (catalogue / compare / deals) | Жания (wishlist / boards / account) |
|---|---|---|---|
| 1 | Новое nullable-поле в модели + 2 теста | `Product.returnPolicy` → `product_facts.dart` | `Board.color` или `Wish.link` → форма / tile |
| 2 | Новый статус → новое исключение | 429 → `TooManyRequestsException`, затем исправить `describe_error.dart` и `error_view.dart` (их укажет компилятор) | то же (общий `core`) |
| 3 | Вычисляемое поле + `select` | `DealsNotifier.readyCount` → бейдж на кнопке Deals | `WishlistNotifier.boughtCount` или «ближайший дедлайн» → бейдж через `select` |
| 4 | Фильтр/сортировка чипами в модели | сортировка Deals (по gap / по названию) копией списка | **уже есть** (чипы статуса); сортировка по дате: копия `[..._items]..sort(deadline)` |
| 5 | Валидатор от другого поля | — | target ≤ price **уже есть**; для board: «название не равно описанию» |
| 6 | Пустое состояние по причине | Compare: пусто → «Browse» (**есть**) | **уже есть**: фильтр → «Show all», иначе «Browse» |
| 7 | Возраст кэша в баннере | **уже есть** (`StaleBanner.age`) | — |
| 8 | Duplicate / Share as text | Share: `Clipboard.setData(ClipboardData(text: '${p.title} — \$${p.finalPrice}'))` | Duplicate wish: форма с `wish.copyWith(id: '')`, `isNew: true` (учтите правило «нельзя дважды») |
| 9 | Запрос, переживающий уход с экрана | `product_detail_screen.dart` `_refresh`: `if (!mounted) return;` | `board_form_dialog.dart` `_save`: `if (mounted) Navigator.pop` |
| 10 | Widget-тест 503 + Retry | **есть** `catalogue_screen_test`, `deals_screen_test` | `boards_screen_test` (500) → скопировать с 503 |
| 11 | Перенести значение в правильное хранилище | секрет → secure; мелкая настройка → prefs; данные → файл | то же |
| 12 | Bump версии + релиз | 1.1.0+3 → 1.1.1+4, команды из раздела 0 | — |
| 13 | Посаженный дефект | см. раздел 6 | см. раздел 6 |

**Задача 2, код (одинаковый для обоих):**
```dart
// api_exception.dart
class TooManyRequestsException extends ApiException { const TooManyRequestsException(); }
// api_client.dart, _check, ПЕРЕД `if (status >= 400)`
if (status == 429) throw const TooManyRequestsException();
// компилятор покажет: describe_error.dart и error_view.dart → добавить ветки
```

**Задача 3, Дарын (бейдж Deals):**
```dart
// в wishlist_screen.dart вместо иконки Deals:
Builder(builder: (context) {
  final ready = context.select<DealsNotifier, int>((d) => d.readyCount);
  return IconButton(
    icon: Badge(isLabelVisible: ready > 0, label: Text('$ready'),
        child: const Icon(Icons.local_offer_outlined)),
    onPressed: () => Navigator.pushNamed(context, Routes.deals));
}),
// тест: DealsNotifier с FakeDealsRepository → readyCount == 1
```

---

## 5. Вопросы о решениях партнёра (их надо знать ОБОИМ)

**О зоне Дарына (может спросить Жанию):**
- *Почему 401 обрабатывается в ApiClient, а не в экранах?* Одно место: любой запрос с 401 вызывает `onUnauthorized` → `sessionExpired()` → AuthGate. Ни один экран не может «забыть» обработать.
- *Как работает infinite scroll?* `ProductGrid` слушает прокрутку; когда до конца < 400 px, вызывается `loadMore()`, запрос идёт с `skip = items.length`, ответ дописывается в конец. Остановка — когда `items.length >= total`. Повторные вызовы игнорируются, пока страница грузится.
- *Почему в кэш пишется только первая страница?* Иначе файл растёт без конца, и в нём смешиваются старые страницы.
- *Где соединение в Deals?* `Deal.join()` в модели, есть тест. Репозиторий только загружает wishes и товары параллельно (`Future.wait`).
- *Почему Compare хранит целые товары в файле, а не id в prefs?* Чтобы после перезапуска без сети сравнение открылось.

**О зоне Жании (может спросить Дарына):**
- *Почему boardId хранится в wish, а не список wish-ов в board?* Перенос wish в другую подборку — один PUT вместо двух.
- *Что будет с wish-ами при удалении board?* Останутся в вишлисте, в форме покажут «No board».
- *Почему при офлайне список не пропадает?* `load()` при ошибке не очищает `_items`; экран показывает список + `ErrorBanner` (F9).
- *Где решается, куда идти после выхода?* Только в `AuthGate`: слушает `AuthNotifier`, при `signedIn → false` чистит данные и делает `pushNamedAndRemoveUntil(login)`.
- *Где хранится флаг onboarding и почему?* `shared_preferences`: не секрет, одно bool, читается до `runApp`.

---

## 6. Посаженный дефект — симптом → причина

| Симптом | Где искать | Неделя / тема |
|---|---|---|
| `setState() or markNeedsBuild() called during build` | `load()` прямо в `initState` без `addPostFrameCallback` | state |
| бесконечная подгрузка / одна страница 3 раза | `loadMore` без проверки `_loadingMore` / `hasMore` | networking |
| дубли товаров при прокрутке | `skip` не равен `_items.length` | networking |
| после 401 остаёмся на экране | `onUnauthorized` не подключён в `main.dart` | architecture |
| при выходе видны чужие wish-и | `onSignedOut` не вызывает `reset()` | state |
| ошибка исчезает «молча» | `catch (e) {}` | quality |
| `type 'int' is not a subtype of 'double'` | `as double` вместо `read<num>().toDouble()` | networking |
| Compare пустой после перезапуска | `getTemporaryDirectory()` / нет `save()` | storage |
| бейдж перестраивается на каждый notify | `watch` вместо `select` | state |
| `setState() called after dispose()` | нет `mounted` после `await` | async |
| сортировка ломает порядок с сервера | `_items.sort()` вместо `[..._items]..sort()` | state |

Второй человек называет тест: `catalogue_notifier_test` (loadMore), `auth_gate_test` (401), `deal_test` (join), `wishlist_notifier_test` (offline / 404 / фильтр), `boards_notifier_test` (имя, delete), `compare_notifier_test` (максимум 3).
