# Dawn of War 4 Selection Fix — исправление выбора отрядов (DoW4)

**Dawn of War 4 control group selection fix** · исправление выделения отрядов и групп в **Warhammer 40,000: Dawn of War IV**

Возвращает привычный выбор групп, как в старых частях (Dawn of War 1, 2, 3): **по цифре выделяется только эта группа, соседние отряды больше не подхватываются.**

> Ищешь «DoW4 выделяются соседние отряды», «Dawn of War 4 выбор группы баг», «как убрать выделение соседних отрядов», «DoW 4 control group selects nearby squads»? Тебе сюда.

**Проблема:** нажимаешь цифру группы, отправляешь отряд, а вместе с ним выделяются соседние отряды. Чтобы это сбросить, приходится кликать ЛКМ и выбирать группу заново.

**Что делает программа:** когда ты нажимаешь цифру группы, она сама кликает ЛКМ (это сбрасывает выделение) и только потом нажимает цифру. В итоге выбирается только эта группа.

## Скачать

👉 [**DoW4SelectFix.exe** — последний релиз](../../releases/latest)

Один файл, ничего дополнительно ставить не нужно.

## Как поставить

1. Запусти `DoW4SelectFix.exe`.
2. Если Windows покажет «Неизвестный издатель», нажми **«Подробнее» → «Выполнить в любом случае»**.
3. На вопрос «Установить?» нажми **«Да»**.
4. У часов появится значок **H**. Программа работает и дальше запускается сама вместе с Windows.
5. Играй как обычно.

## Управление

| Клавиша | Что делает |
|---|---|
| `1`–`0` | Вызов группы с автосбросом выделения (двойное нажатие наводит камеру на отряд) |
| `Ctrl` / `Shift` + цифра | Назначить / добавить в группу (программа их не трогает) |
| `Ctrl+Alt+F10` | Включить / выключить |
| `Ctrl+Alt+F11` | Кликать всегда в безопасную точку (там, где сейчас мышь), а не под курсором. Нажми ещё раз, чтобы вернуть клик под курсором |
| `Ctrl+Alt+F12` | Вручную привязать к игре, если она не определилась сама |

Правый клик по значку **H** в трее: вкл/выкл, автозапуск, **сброс настроек**, **удаление**.

Ещё удалить можно так: запусти exe ещё раз и выбери «Нет — удалить».

## Если не работает

- В игре нажми `Ctrl+Alt+F12`.
- Если игра запущена от администратора, программу тоже запускай от администратора.
- Антивирус может ругаться: на exe, собранные из AutoHotkey, бывают ложные срабатывания. Исходник открыт: [`DoW4SelectFix.ahk`](DoW4SelectFix.ahk).
- Программа работает только когда активно окно игры. Перехватываются только «голые» цифры.

## Сборка из исходников

Нужны [AutoHotkey v2](https://www.autohotkey.com) и [Ahk2Exe](https://github.com/AutoHotkey/Ahk2Exe/releases), подробности в `build.cmd`. Без сборки скрипт можно запустить и напрямую через AutoHotkey v2.

## Важно

Это неофициальная фанатская утилита. Она никак не связана с Relic Entertainment, SEGA и Games Workshop. Игру программа не изменяет, только нажимает клавиши и кликает мышью. Использовать в онлайне на свой риск.

---

### English — Dawn of War 4 control group / squad selection fix

**Problem:** in Dawn of War IV, when you recall a control group and move it, nearby squads get selected too, and you have to left-click to clear the selection and reselect.

**Fix:** restores classic control-group selection in **Dawn of War IV**. When you press a group key (`1`–`0`), it first sends a left click to clear the sticky selection of nearby squads, then presses the key, so only that group gets selected. Download the exe from [Releases](../../releases/latest), run it and choose "Yes" to install with autostart. The tray menu has reset and uninstall. Unofficial fan tool, not affiliated with Relic, SEGA or Games Workshop. MIT license.
