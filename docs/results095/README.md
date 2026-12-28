# ROMA 0.9.5 · журнал расследования и воспроизведения

## Сигнал 11

В [0.9.4](../results094/first-attempt.log) и [первой сборке 0.9.5](repeat-failure.log) процесс Godot на Linux аварийно завершался при ускоренной симуляции. [Хеши первой сборки](before-audio.sha256) отличаются от хешей опубликованных пакетов. Второй случай произошёл при одновременном запуске двух экземпляров в разных каталогах сохранений. На второй паре прогонов последней меткой процесса с ресурсами APK была Harbour. Одновременный запуск с данными EXE дошёл до Фарсала. Обе трассы содержат одинаковые смещения в исполняемом файле Godot в кадрах 2–7. Драйвер звука Dummy сохраняет отдельный поток микшера.

В официальном бинарнике нет отладочных символов. Сопоставление машинного кода с ближайшими строками диагностики привело к AudioServer. Отдельно проверили исходники Godot 4.7.2.

- [AudioStreamPlayer](https://github.com/godotengine/godot/blob/ed1daf0bf001b61586d9930840f2f1394092c079/scene/audio/audio_stream_player.cpp#L71-L79) обновляет громкость активных воспроизведений.
- [AudioServer](https://github.com/godotengine/godot/blob/ed1daf0bf001b61586d9930840f2f1394092c079/servers/audio/audio_server.cpp#L1345-L1386) меняет данные маршрутизации. [Поток микшера](https://github.com/godotengine/godot/blob/ed1daf0bf001b61586d9930840f2f1394092c079/servers/audio/audio_server.cpp#L449-L452) читает их, [главный поток](https://github.com/godotengine/godot/blob/ed1daf0bf001b61586d9930840f2f1394092c079/servers/audio/audio_server.cpp#L1631-L1639) откладывает очистку. При --fixed-fps скорость прохождения кадров может сильно отличаться от времени звукового устройства.
- [Обработчик краха](https://github.com/godotengine/godot/blob/ed1daf0bf001b61586d9930840f2f1394092c079/platform/linuxbsd/crash_handler_linuxbsd.cpp#L106-L110) посылает уведомление, которое [SceneTree](https://github.com/godotengine/godot/blob/ed1daf0bf001b61586d9930840f2f1394092c079/scene/main/scene_tree.cpp#L925-L931) передаёт корню сцены. Сообщение о вызове propagate_notification из другого потока может быть следствием самого падения.

[Изменение 0f9791d](https://github.com/elcin31/game-astra/commit/0f9791d) закрепило шесть слоёв окружения за отдельными шинами. При смене окружения меняется уровень шины. Повторный вход находит шину по имени. Воспроизведение коротких эффектов осталось в пуле из семи источников.

[Повтор](repeat.log) дал четыре успешные пары запусков. В [независимом тесте](mixer.log) для каждого экспорта проверялись три цикла создания, 5 400 обновлений, смена уровней, число шин и освобождение ссылок после остановки. Эти наблюдения не доказывают причину ошибки или её окончательное устранение. Для подтверждения нужны сборка движка с символами, дамп при повторном сбое и сравнение под такой же нагрузкой.

## Переход через пользовательское меню

Использовался отдельный тестовый префикс Wine на Xvfb 1280×720. В нём нет пользовательских слотов. Ниже подготовка контрольной пары в Linux с Godot 4.7.2.

```bash
set -eu
qa=$(mktemp -d)
export XDG_DATA_HOME="$qa/data" ROMA_TEST_HOME="$qa/data"
mkdir -p "$qa/data"
git show v0.9.4:dist/ROMA-Windows-x64.zip > "$qa/old.zip"
unzip -q "$qa/old.zip" ROMA.exe -d "$qa/old"
unzip -q dist/ROMA-Windows-x64.zip ROMA.exe -d "$qa/new"
godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$qa/old/ROMA.exe" --script "$PWD/tests/dispatch95.gd" -- seed
profile="Godot/app_userdata/ROMA - Fall of the Republic"
localdir="$qa/data/godot/app_userdata/ROMA - Fall of the Republic"
(cd "$localdir" && sha256sum roma_history_3) > "$qa/manual.sums"
```

Скопируйте файлы roma_history_* из localdir в пустой каталог %APPDATA%/Godot/app_userdata/ROMA - Fall of the Republic тестового префикса. Профиль подготовлен непосредственно у цели главы IV на старом коде. Это искусственная начальная позиция.

1. Запустите распакованный новый ROMA.exe с параметрами `--rendering-method gl_compatibility --rendering-driver opengl3 --resolution 1280x720 --audio-driver Dummy`. В этом процессе нет тестового скрипта.
2. Выберите [хроники](../0.9.5/w95-restart.jpg), [HISTORICA · Продолжить](../0.9.5/w95-select.jpg). Возьмите [ларец](../0.9.5/w95-will.jpg) клавишей E. Убедитесь, что [цель сменилась](../0.9.5/w95-carry.jpg). Нажмите C, проверьте [исчезновение подсказки поручителей](../0.9.5/w95-surety.jpg). Закройте окно Alt+F4.
3. Повторно запустите EXE и продолжите ту же историю. [После перезапуска](../0.9.5/w95-restore.jpg) ларец виден, новая цель ведёт к свидетелям. Направление взгляда сбрасывается. Снова нажмите C и закройте окно.
4. Укажите в переменной saves путь к каталогу слотов внутри этого префикса. Проверьте копии в новом каталоге.

```bash
(cd "$saves" && sha256sum -c "$qa/manual.sums")
export XDG_DATA_HOME="$qa/check" ROMA_TEST_HOME="$qa/check"
out="$qa/check/godot/app_userdata/ROMA - Fall of the Republic"
mkdir -p "$out"
cp "$saves"/roma_history_* "$out/"
godot --headless --audio-driver Dummy --fixed-fps 60 --main-pack "$qa/new/ROMA.exe" --script "$PWD/tests/dispatch95.gd" -- inspect
```

[Результат](native-upgrade.log) подтверждает шаг 1, 39 монет, казну 8 и отметку о поручителях. У ручного слота 3 остались шаг 0, 37 монет и казна 6. Хеш ручного слота совпал байт в байт. Точные значения проверены повторным чтением через обновлённый драйвер.

## Неполные прогоны

[Промежуточный журнал](interrupted.ndjson) и [замеры процесса](interrupted-process.csv) относятся к прерванному запуску до замены аудиошин. Ранее стенд также прерывал длительное испытание при остановке среды. В двух попытках с временным каталогом на tmpfs Wine сообщил free(): invalid pointer до инициализации движка. Обычный рабочий каталог скрипта и системный TMPDIR позволили запустить EXE. Связь между сообщением Wine и отказом в движке не установлена. Неполные промежутки не объединены с итоговым стресс-тестом.
