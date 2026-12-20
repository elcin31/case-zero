# CASE ZERO
*Nobody is innocent.*

Одиночный офлайн-детектив на русском и английском. 17 ноября 1998 года бывшему детективу Эдриану Коулу приходит письмо из прошлого. В Блэкхейвене нашли тело репортёра. За ответом придётся идти в порт.

**1.0-alpha.1 — предварительная сборка.** [Скачать APK](https://raw.githubusercontent.com/elcin31/case-zero/f5bb622f1ef093b5f8bab9ab45f6fc79e97f3c3c/CASE_ZERO_1.0_ANDROID.apk) · [Отчёт](DEVELOPMENT_STATUS.md) · [Проверки](TEST_REPORT.md) · [Ограничения](PERFORMANCE.md)

## Первые минуты
Выберите «Новая игра». Закройте журнал кнопкой «Назад». Слева тяните палец для ходьбы, дальше от центра для бега. Справа вращайте камеру. Щипок меняет расстояние. На компьютере работают стрелки и мышь. Подойдите к левой части стола и нажмите «Стол». Шкаф с латунной ручкой в дальнем левом углу. В «Дело» после сбора материалов выберите «Сформулировать версию». Прогресс сохраняется автоматически. Перед новой игрой сделайте ручное сохранение через паузу.

В дальнейшем строки с адресами в журнале доставляют ко входу за 15 игровых минут. Нажмите «Войти». Улики со стола и из шкафа в разных зданиях. Покажите одну из них свидетелю. Дополнительные заключения можно получить в FORENSICS или RECORDS через «Дело → Экспертиза». Для доски включите «Нить» и выберите две карточки. Повторите для удаления связи. После пролога доступны «Агентство» и свободные дела.

## Сборка
- Godot 4.7.2 Standard и совпадающие Android export templates. Использован Compatibility. Проект открывается из корня.
- Установите JDK 17, Android SDK Platform Tools и Build Tools (проверено с 35.0.0, целевой API 36). Укажите Java SDK Path и Android SDK Path в Editor Settings → Export → Android. Добавьте каталог Build Tools в PATH. Сборка использует готовый шаблон без Gradle. [Документация Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html).
- Для подписи задайте в окружении GODOT_ANDROID_KEYSTORE_RELEASE_PATH, GODOT_ANDROID_KEYSTORE_RELEASE_USER и GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD. Не добавляйте ключ или значения переменных в Git. Собственный ключ не заменит подпись ранее установленной версии.
- Выполните команды ниже из корня. В Linux с DISPLAY тесты включат отрисовку и три размера окна. При первом запуске импортируйте проект до тестов.

```sh
godot --headless --import
tools/verify.sh
tools/android.sh
adb install -r build/CASE_ZERO_1.0_ANDROID.apk
adb shell am start -n com.blackhaven.casezero/com.godot.game.GodotAppLauncher
```

[Дизайн](GAME_DESIGN.md) · [Устройство](ARCHITECTURE.md) · [Сюжет со спойлерами](STORY_BIBLE.md) · [План](DEVELOPMENT_PLAN.md) · [Права](ASSET_LICENSES.md) · [История](CHANGELOG.md)

## Кадры из игры
Снимки сделаны в Godot под Linux через tests/render.gd. Это кадры текущей 3D-сцены.

![Меню](docs/menu.png)
![Улица](docs/street.png)
![Офис](docs/office.png)
![Журнал](docs/journal.png)

Кадр из APK на Android Emulator, AOSP 9 x86-64, Mesa через OpenGL ES Translator.

![Пролог на Android](docs/android-prologue.png)

![Офис на Android](docs/android-office.png)

Дополнительный Linux-тест tools/interruption.sh завершает собственный дочерний процесс Godot в изолированном тестовом каталоге и проверяет восстановление резервной копии в новом процессе.

![Меню после перезапуска на Android](docs/android-menu.png)
