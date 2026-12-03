# Flutter Cloud Tasks — готовый учебный проект

Демонстрационное Flutter-приложение с настоящей регистрацией пользователей и облачным хранением задач.

## Что реализовано

- Регистрация и вход по email/паролю через Firebase Authentication.
- Сброс пароля по email.
- Создание, просмотр, редактирование и удаление задач в Cloud Firestore.
- Отдельная коллекция задач для каждого пользователя.
- Мгновенное обновление списка через Firestore snapshots.
- Поиск, фильтр по статусу, приоритет задачи.
- Firestore Security Rules: пользователь имеет доступ только к своим документам.
- Один Flutter-код для Web, Android и iOS.

## Важно перед первым запуском

В архиве намеренно нет `lib/firebase_options.dart`: этот файл уникален для Firebase-проекта и должен быть сгенерирован для вашего проекта. Не используйте чужой Firebase config.

## 1. Подготовить Flutter-проект

Рекомендуется Flutter 3.27+ и Dart 3.6+.

Распакуйте архив и откройте терминал в папке `flutter_cloud_tasks`.

Если папки платформ ещё не созданы, выполните:

```bash
flutter create --platforms=web,android,ios .
```

Затем:

```bash
flutter pub get
```

## 2. Создать Firebase-проект

1. Откройте https://console.firebase.google.com/
2. Создайте проект, например `cloud-tasks-demo`.
3. В Firebase Console откройте Build → Authentication → Get started.
4. В Sign-in method включите Email/Password.
5. Откройте Build → Firestore Database → Create database.
6. Создайте базу данных в production mode.
7. Не включайте публичный доступ к базе.

## 3. Установить инструменты Firebase

Установите Firebase CLI (если ещё не установлен):

```bash
npm install -g firebase-tools
firebase login
```

Установите FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
```

Если команда `flutterfire` не находится, добавьте Dart pub cache bin в PATH. На macOS с zsh обычно:

```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
```

Чтобы сохранить PATH, добавьте эту строку в `~/.zshrc`, затем откройте новый терминал.

## 4. Подключить приложение к Firebase

Из корневой папки проекта:

```bash
flutterfire configure
```

Выберите созданный Firebase project и платформы:
- Android
- iOS
- Web

Команда создаст `lib/firebase_options.dart` и зарегистрирует приложения соответствующих платформ в Firebase.

После этого:

```bash
flutter pub get
```

## 5. Установить правила безопасности Firestore

Файл `firestore.rules` уже находится в проекте.

Опубликуйте правила:

```bash
firebase use --add
```

Выберите ваш Firebase project и задайте alias, например `default`.

Затем:

```bash
firebase deploy --only firestore:rules
```

Правила разрешают чтение и изменение задач только тому пользователю, чей Firebase UID совпадает с `userId` в пути `/users/{userId}/tasks/{taskId}`. Остальные документы запрещены.

## 6. Проверить приложение локально

Web:

```bash
flutter run -d chrome
```

Или:

```bash
flutter run -d web-server --web-port 8080
```

Android:

```bash
flutter run
```

Для первого теста:
1. Зарегистрируйте тестовый email.
2. Создайте несколько задач.
3. Выйдите и войдите снова.
4. Проверьте, что задачи остались.
5. Зарегистрируйте второй аккаунт и убедитесь, что он не видит задачи первого.

## 7. Деплой Flutter Web на Firebase Hosting

Соберите web:

```bash
flutter build web --release
```

Убедитесь, что в `firebase.json` public directory указан как `build/web`.

Опубликуйте Hosting:

```bash
firebase deploy --only hosting
```

Firebase выдаст адрес вида:

```text
https://YOUR-PROJECT.web.app
```

Эту ссылку можно отправить преподавателю. Он сможет зарегистрироваться и тестировать приложение в браузере.

## 8. Сборка Android APK

```bash
flutter build apk --release
```

Файл появится здесь:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Передайте APK преподавателю для установки на Android. Для удобной раздачи можно использовать Firebase App Distribution или GitHub Releases.

## 9. Сборка iOS

Для сборки iOS нужен Mac с Xcode:

```bash
flutter build ios --release
```

Для установки на собственный iPhone можно использовать Xcode и бесплатную Apple Personal Team подпись (с ограничениями и периодическим переподписанием). Для распространения через TestFlight требуется Apple Developer Program.

Преподаватель может тестировать мобильную адаптацию веб-версии на iPhone через Safari без установки нативного приложения.

## 10. Перед отправкой преподавателю

- [ ] Включён Email/Password в Firebase Authentication.
- [ ] Создана Firestore Database.
- [ ] Выполнен `flutterfire configure` для Android, iOS и Web.
- [ ] Опубликованы `firestore.rules`.
- [ ] Проверена регистрация и вход.
- [ ] Проверено создание/редактирование/удаление задач.
- [ ] Проверено разделение данных между двумя аккаунтами.
- [ ] Web опубликован и проверен по публичной ссылке.
- [ ] APK установлен и проверен на Android (если требуется).

## Примечания

- Firebase Spark имеет бесплатные квоты и ограничения. Перед защитой проверьте актуальные лимиты Firebase.
- Не храните пароли пользователей в Firestore: Firebase Authentication управляет паролями.
- `firebase_options.dart` содержит идентификаторы конфигурации приложения, но не заменяет Security Rules.
- Не публикуйте service account JSON и приватные ключи в GitHub.
- Приложение хранит задачи по UID пользователя. Это общая облачная база Firebase, но приватные записи каждого пользователя изолированы правилами доступа.
