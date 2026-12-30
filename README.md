# OCBM.WORK – Samsung C480W for Mac

**English** · [Deutsch](#deutsch) · A project by [OCBM.WORK](https://ocbm.work)

Print in colour and scan with the Samsung Xpress C480W on current macOS versions, without the old Samsung drivers.

![App window](docs/app-de.png)

## Why this exists

Hi, nice to have you here! My Samsung C480W still prints and scans perfectly well. Only the drivers became outdated, and suddenly it was no longer usable with my Mac. Throwing away a working printer for that? No thanks.

I am surely not the only one who still has this printer and would like to keep using it. So I am sharing this solution with you, free of charge. I would like to keep developing it, so that our printers can stay in use for as long as toner is available for them.

Does something not work, or do you have an idea? Just [write to me here](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues). You don't need to be a technician, and every report helps the next person.

## Install

You need a Mac with an Apple chip and macOS 13 or later.

1. Switch the printer on and connect it by USB.
2. Download `Samsung-C480W-….pkg` from the [latest release](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/releases/latest) and open it.
3. macOS blocks the file at first, because the package is not signed with a paid Apple developer certificate. Click “Done”, open **System Settings → Privacy & Security**, scroll down and choose **Open Anyway**. Only do this if you downloaded the file from this page.
4. Follow the installer. Afterwards you have the printer **Samsung C480W (USB)** and the app **Samsung C480W** for scanning.

If the printer was not connected during installation, click **Set up printer** in the app.

## What works

Tested on one device, a C480W, with macOS 27.4 on a MacBook Air:

| Function | USB | Wi-Fi |
|---|---|---|
| Colour printing | tested | included, not tested |
| Scanning from the glass, PDF and JPG | tested | included, not tested |
| Scanning from a feeder | not tested, the C480W has no feeder | included, not tested |

Other C48x models such as C480, C480FN and C480FW may work, but are not tested. Reports are welcome as an [issue](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues).

For Wi-Fi, the Mac and the printer must be on the same network. Choose “Wi-Fi” in the app and enter the printer's IP address. The app scans through port 9400 and prints through port 9100.

## Linux and Windows

The app and the installer are for the Mac. This is the situation on other systems:

| System | Solution | Status |
|---|---|---|
| Linux | Script in this project: colour printer with our printer description, scanning with SANE and the app “Document Scanner” | experimental, not yet tested with a real printer |
| Windows | Original driver from [HP](https://support.hp.com/us-en/product/details/hp/16462546/), which took over support for Samsung printers | not part of this project, not tested by us |

**Linux** (Debian, Ubuntu, Fedora, Arch and relatives): connect the printer by USB, then run

```bash
git clone https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC.git
cd OCBM.WORK-SAMSUNG-C480W-MAC
linux/install.sh
```

The goal is a solution on Linux and Windows that you can rely on every day. Do you use one of these systems and have the printer? [Your test result](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues) helps a lot.

## The big goal

This started with one printer. It should become much more: one free app that brings many printers and scanners back to life that their makers no longer support. In the end it should be as complete and easy to use as commercial programs such as VueScan, but open source and with its own design.

**For that we need you.** Do you have an old device, can you test, translate, design or write code? [Here is how to join in](CONTRIBUTING.md). Or simply [report your device](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues/new?template=device.yml).

## What comes next

Next up is version 1.1 with a preview in the app. After that come finding the printer automatically and printing right from the app. See the [to-do list by version](ROADMAP.md).

## How it works

- **Printing:** The printer understands PostScript 3. A small printer description (PPD) is enough, and macOS does the rest. Apple has announced that a future CUPS version will drop PPD files.
- **Scanning:** The app uses the free [SANE](http://www.sane-project.org/) driver `xerox_mfp`, which is built in.
- **Important for developers:** Colour scans without JPEG transfer crash the printer firmware, and the printer restarts. SANE must therefore be built with libjpeg. The build script checks this.

The app collects no data. It only connects to your printer.

## Build it yourself

Requires the Xcode Command Line Tools.

```bash
scripts/build-sane.sh   # SANE, libusb and libjpeg from verified source archives
scripts/test.sh         # tests without a device
scripts/build-pkg.sh    # app and installer in dist/
```

## About me

I am the person behind OneCreativeBeardedMan, from the canton of Zug in Switzerland. I write books, make music and design. Under OCBM.WORK I develop tools that help with practical, everyday tasks. This project is one of them.

- Software and tools: [ocbm.work](https://ocbm.work)
- Books, music and design: [onecreativebeardedman.com](https://onecreativebeardedman.com)

## Team

- **OneCreativeBeardedMan:** idea, tests with the real printer, design
- **Barto:** programming and documentation. Barto is an AI assistant (Claude by Anthropic), not a person

## Uninstall

Delete the app from the Applications folder and remove the printer in **System Settings → Printers & Scanners**.

## Licence

Own code: [MIT](LICENSE). Bundled programs: [THIRD-PARTY.md](THIRD-PARTY.md).

An unofficial project by OCBM – OneCreativeBeardedMan, [ocbm.work](https://ocbm.work). Not affiliated with Samsung or HP. Not affiliated with Hamrick Software (VueScan) either. All brand names belong to their owners. No warranty.

---

## Deutsch

Ein Projekt von [OCBM.WORK](https://ocbm.work).

Farbig drucken und scannen mit dem Samsung Xpress C480W auf aktuellen macOS-Versionen, ohne die alten Samsung-Treiber.

### Warum es das gibt

Hallo, schön, dass du da bist! Mein Samsung C480W druckt und scannt noch einwandfrei. Nur die Treiber sind veraltet, und plötzlich konnte ich ihn am Mac nicht mehr richtig benutzen. Deswegen einen funktionierenden Drucker wegwerfen? Nein, danke.

Ich bin bestimmt nicht der Einzige, der diesen Drucker noch hat und ihn gern weiter benutzen möchte. Darum teile ich die Lösung kostenlos mit dir. Ich möchte sie weiterentwickeln, damit unsere Drucker so lange laufen, wie es noch Toner für sie gibt.

Klappt etwas nicht, oder hast du eine Idee? [Schreib mir einfach hier](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues). Du musst dafür kein Technikprofi sein, und jede Rückmeldung hilft auch den Nächsten.

### Installieren

Du brauchst einen Mac mit Apple-Chip und macOS 13 oder neuer.

1. Schalte den Drucker ein und verbinde ihn per USB.
2. Lade `Samsung-C480W-….pkg` aus der [neusten Version](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/releases/latest) und öffne die Datei.
3. macOS blockiert die Datei zuerst, weil das Paket nicht mit einem kostenpflichtigen Apple-Entwicklerzertifikat signiert ist. Klicke auf «Fertig», öffne **Systemeinstellungen → Datenschutz & Sicherheit**, scrolle nach unten und wähle **Dennoch öffnen**. Mach das nur, wenn du die Datei von dieser Seite geladen hast.
4. Folge dem Installationsprogramm. Danach hast du den Drucker **Samsung C480W (USB)** und die App **Samsung C480W** zum Scannen.

War der Drucker bei der Installation nicht verbunden, klicke in der App auf **Drucker einrichten**.

### Was funktioniert

Getestet an einem Gerät, einem C480W, mit macOS 27.4 auf einem MacBook Air:

| Funktion | USB | WLAN |
|---|---|---|
| Farbdruck | getestet | eingebaut, nicht getestet |
| Scannen vom Glas, PDF und JPG | getestet | eingebaut, nicht getestet |
| Scannen über einen Einzug | nicht getestet, der C480W hat keinen Einzug | eingebaut, nicht getestet |

Andere C48x-Modelle wie C480, C480FN und C480FW könnten funktionieren, sind aber nicht getestet. Rückmeldungen gern als [Issue](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues).

Für WLAN müssen Mac und Drucker im selben Netz sein. Wähle in der App «WLAN» und gib die IP-Adresse des Druckers ein. Die App scannt über Port 9400 und druckt über Port 9100.

### Linux und Windows

Die App und das Installationspaket sind für den Mac. So sieht es auf anderen Systemen aus:

| System | Lösung | Stand |
|---|---|---|
| Linux | Skript in diesem Projekt: Farbdrucker mit unserer Druckerbeschreibung, Scannen mit SANE und der App «Dokumentenscanner» | Versuch, noch nicht mit einem echten Drucker getestet |
| Windows | Originaltreiber von [HP](https://support.hp.com/us-en/product/details/hp/16462546/), das die Betreuung der Samsung-Drucker übernommen hat | nicht Teil dieses Projekts, von uns nicht getestet |

**Linux** (Debian, Ubuntu, Fedora, Arch und Verwandte): Verbinde den Drucker per USB und führe die drei Befehle aus dem englischen Abschnitt [Linux and Windows](#linux-and-windows) aus.

Das Ziel ist eine Lösung für Linux und Windows, auf die du dich im Alltag verlassen kannst. Nutzt du eines dieser Systeme und hast den Drucker? [Dein Testergebnis](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues) hilft sehr.

### Das grosse Ziel

Angefangen hat es mit einem Drucker. Daraus soll viel mehr werden: eine kostenlose App, die viele Drucker und Scanner wieder zum Laufen bringt, die der Hersteller nicht mehr unterstützt. Am Ende soll sie so umfassend und einfach sein wie kommerzielle Programme, etwa VueScan, aber quelloffen und mit eigener Gestaltung.

**Dafür brauchen wir dich.** Hast du ein altes Gerät, kannst du testen, übersetzen, gestalten oder programmieren? [So machst du mit](CONTRIBUTING.md#deutsch). Oder [melde einfach dein Gerät](https://github.com/Onecreativebeardedman/OCBM.WORK-SAMSUNG-C480W-MAC/issues/new?template=device.yml).

### Wie es weitergeht

Als Nächstes kommt Version 1.1 mit einer Vorschau in der App. Danach folgen die automatische Druckersuche und das Drucken direkt aus der App. Siehe [To-do-Liste nach Versionen](ROADMAP.md#deutsch).

### Über mich

Ich bin der Mensch hinter OneCreativeBeardedMan, aus dem Kanton Zug in der Schweiz. Ich schreibe Bücher, mache Musik und gestalte. Unter OCBM.WORK entwickle ich Werkzeuge, die bei praktischen Aufgaben im Alltag helfen. Dieses Projekt ist eines davon.

- Software und Werkzeuge: [ocbm.work](https://ocbm.work)
- Bücher, Musik und Design: [onecreativebeardedman.com](https://onecreativebeardedman.com)

### Team

- **OneCreativeBeardedMan:** Idee, Tests am echten Drucker, Gestaltung
- **Barto:** Programmierung und Dokumentation. Barto ist ein KI-Assistent (Claude von Anthropic), kein Mensch

### Entfernen

Lösche die App aus dem Ordner «Programme» und entferne den Drucker unter **Systemeinstellungen → Drucker & Scanner**.

### Lizenz

Eigener Code: [MIT](LICENSE). Mitgelieferte Programme: [THIRD-PARTY.md](THIRD-PARTY.md). Die App sammelt keine Daten und verbindet sich nur mit deinem Drucker.

Inoffizielles Projekt von OCBM – OneCreativeBeardedMan, [ocbm.work](https://ocbm.work). Keine Verbindung zu Samsung oder HP. Auch keine Verbindung zu Hamrick Software (VueScan). Alle Markennamen gehören ihren Inhabern. Ohne Gewähr.
