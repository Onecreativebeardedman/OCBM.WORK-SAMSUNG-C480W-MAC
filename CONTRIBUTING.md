# Join in

**English** · [Deutsch](#deutsch)

Nice that you want to help! The big goal: bring printers and scanners back to life that still work, but that their makers no longer support. Nobody can do that alone, because every device has to be tested by someone who owns it. You don't need to be a programmer.

## How you can help

| You want to … | This is how |
|---|---|
| report your printer or scanner | [Report a device](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues/new?template=device.yml) |
| report a problem | [Report a problem](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues/new?template=problem.yml) |
| share an idea, ask a question or say hello | [Discussions](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/discussions) |
| translate or improve texts | Edit the file on GitHub with the pencil icon and suggest the change |
| write code | Pick something from the [to-do list](ROADMAP.md), briefly say in the discussions what you are working on, then open a pull request |

## How a new device is added

1. **Printing:** Many devices understand a common language such as PostScript, PCL or AirPrint (URF). Then a printer description is often enough. The device tells us by USB what it understands.
2. **Scanning:** The free SANE software already knows many scanners. [Check the list](http://www.sane-project.org/sane-supported-devices.html).
3. **Testing:** Someone with the real device tests printing and scanning. Only then do we list it as working.

This command in the Mac's Terminal shows what your device understands. It hides the serial number:

```bash
lpinfo -l --include-schemes usb -v | sed -E 's/(serial=|SERN:)[^;&]*/\1XXX/g'
```

## For code

- Run `scripts/test.sh` before you open a pull request.
- Say honestly what you tested and with which device.
- Only contribute code that you wrote yourself or whose licence allows it. No drivers or program parts taken from manufacturers.
- Your own contributions are published under the [MIT licence](LICENSE).
- AI tools are welcome. Please mention them and check the result yourself.

Be friendly and patient. Please don't publish serial numbers, passwords or private documents.

---

## Deutsch

Schön, dass du mithelfen möchtest! Das grosse Ziel: Drucker und Scanner wieder zum Laufen bringen, die noch funktionieren, aber vom Hersteller nicht mehr unterstützt werden. Das schafft niemand allein, denn jedes Gerät muss jemand testen, der es besitzt. Programmieren musst du dafür nicht können.

### So kannst du helfen

| Du möchtest … | So geht es |
|---|---|
| deinen Drucker oder Scanner melden | [Gerät melden](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues/new?template=device.yml) |
| ein Problem melden | [Problem melden](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues/new?template=problem.yml) |
| eine Idee teilen, etwas fragen oder Hallo sagen | [Diskussionen](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/discussions) |
| Texte übersetzen oder verbessern | Datei auf GitHub mit dem Stift-Symbol bearbeiten und die Änderung vorschlagen |
| programmieren | Etwas aus der [To-do-Liste](ROADMAP.md#deutsch) nehmen, in den Diskussionen kurz sagen, woran du arbeitest, und einen Pull Request öffnen |

Du kannst auf Deutsch oder Englisch schreiben.

### So kommt ein neues Gerät dazu

1. **Drucken:** Viele Geräte verstehen eine verbreitete Sprache wie PostScript, PCL oder AirPrint (URF). Dann reicht oft eine Druckerbeschreibung. Was es versteht, meldet das Gerät selbst über USB.
2. **Scannen:** Die freie Software SANE kennt schon viele Scanner. [Zur Liste](http://www.sane-project.org/sane-supported-devices.html).
3. **Testen:** Jemand mit dem echten Gerät testet Drucken und Scannen. Erst dann führen wir es als funktionierend auf.

Den Befehl für das Terminal, der zeigt, was dein Gerät versteht, findest du [im englischen Teil](#how-a-new-device-is-added). Er blendet die Seriennummer aus.

### Für Code

- Führe `scripts/test.sh` aus, bevor du einen Pull Request öffnest.
- Sag ehrlich, was du mit welchem Gerät getestet hast.
- Bring nur Code ein, den du selbst geschrieben hast oder dessen Lizenz es erlaubt. Keine Treiber oder Programmteile von Herstellern.
- Deine eigenen Beiträge erscheinen unter der [MIT-Lizenz](LICENSE).
- KI-Werkzeuge sind willkommen. Bitte nenne sie und prüfe das Ergebnis selbst.

Sei freundlich und geduldig. Bitte veröffentliche keine Seriennummern, Passwörter oder privaten Dokumente.
