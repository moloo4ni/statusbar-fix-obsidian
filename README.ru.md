# Redmi Note 14 Pro 4G (obsidian) — фикс высоты статусбара и шторки

[English version](README.md)

Модуль для Magisk / KernelSU / APatch, исправляющий завышенную высоту
строки состояния, шапки быстрых настроек (QS) и отступы экрана блокировки
на Redmi Note 14 Pro 4G (кодовое имя `obsidian`) при использовании GSI.

Проверенная конфигурация:

- Устройство: Redmi Note 14 Pro 4G (obsidian)
- GSI: LineageOS 23.x (Android 16) от MisterZtr (на базе TrebleDroid)
- Root: Magisk

Другие GSI на Android 15/16 могут работать, но не проверялись — каждый
переопределяемый ресурс сверен с lineage-22.0 (Android 15) и lineage-23.0
(Android 16). GSI на Android 13/14 не поддерживаются: имена ресурсов
SystemUI менялись между версиями.

## Что делает модуль

- Устанавливает два ресурсных оверлея (RRO): для фреймворка (`android`)
  и для SystemUI (`com.android.systemui`).
- Задаёт высоту статусбара 36 dp (24 dp в ландшафте) и подгоняет отступы
  шапки быстрых настроек.
- Обнуляет описание выреза экрана (cutout), чтобы система не навязывала
  минимальную высоту статусбара вокруг отверстия камеры.
- При каждой загрузке сбрасывает runtime-свойства Phh Treble с отступами
  статусбара — иначе они перекрывали бы статические оверлеи. Исходные
  значения сохраняются при первой загрузке и восстанавливаются при
  удалении модуля.

## Предупреждение: отключение выреза экрана

Модуль очищает `config_mainBuiltInDisplayCutout` — система полностью
перестаёт знать о вырезе камеры. Полноэкранные приложения и видео могут
отрисовываться под отверстием камеры. Это осознанный компромисс ради
компактного статусбара; если это мешает — модуль вам не подходит.

## Установка

1. Скачайте свежий zip со страницы Releases.
2. Установите через Magisk, KernelSU или APatch.
3. Перезагрузите устройство.

Отступы Phh Treble модуль сбрасывает автоматически. Если вы ранее задавали
свои значения в Phh Treble Settings → Misc features (диаметр скругления
углов, отступы статусбара) — при загрузке они будут сброшены, а при
удалении модуля восстановлены.

## Сборка из исходников

Требуется: JDK 17+, `zip` и дерево Android SDK с каталогами `build-tools/`
и `platforms/android-*/android.jar`.

На Arch Linux всё ставится из pacman/AUR (пакеты ложатся в
`/opt/android-sdk`, build.sh находит их автоматически):

```
sudo pacman -S jdk17-openjdk zip
paru -S android-sdk-build-tools android-platform
./build.sh
```

На других дистрибутивах — компоненты SDK через sdkmanager от Google
(отдельных дистрибутивных пакетов aapt2/apksigner недостаточно — скрипту
нужна именно структура SDK):

```
sdkmanager "build-tools;35.0.0" "platforms;android-35"
./build.sh
```

SDK ищется через `$SDK_DIR`, `$ANDROID_HOME` или `$ANDROID_SDK_ROOT`
(в этом порядке), по умолчанию — `/opt/android-sdk`. Версии можно
зафиксировать переменными `BUILD_TOOLS_VERSION` и `PLATFORM`:

```
SDK_DIR=~/Android/Sdk BUILD_TOOLS_VERSION=35.0.0 PLATFORM=android-35 ./build.sh
```

Готовый zip появится в `out/`. Оверлеи подписываются публичным AOSP
platform testkey (`keys/`), поэтому сертификат одинаков во всех сборках
и релизах.

## Структура репозитория

```
src/android/res/       RRO фреймворка (высоты статусбара, конфиг выреза)
src/systemui/res/      RRO SystemUI (высоты шапки QS, отступы)
module_template/       скелет модуля (module.prop, service.sh, uninstall.sh)
keys/                  AOSP platform testkey для подписи
build.sh               собирает оба оверлея и пакует zip модуля
```

Пуш тега вида `v*` запускает GitHub Actions: модуль собирается с
зафиксированной версией SDK, zip прикрепляется к релизу.

## Лицензия

GPL-3.0 — см. [LICENSE](LICENSE).
