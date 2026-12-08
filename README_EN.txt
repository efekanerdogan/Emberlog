EMBERLOG - SOULSLIKE BOSS DEATH COUNTER + BOSS CHECKLIST
========================================================
(Dark Souls / Remastered, Dark Souls II / SotFS, Dark Souls III, Sekiro, Elden Ring)

- Counts +1 every time you die and resets per boss.
- You update the boss checklist from a panel (F10).
- Both show up on stream as Browser Sources.

Tip: switch the panel to English with the TR | EN toggle in the top right.
The OBS widget and the boss list follow the same language.


1) No need for DSDeaths anymore
-------------------------------
Emberlog reads the death count from the game's memory by itself (you don't
need to run DSDeaths.exe). The memory addresses come from the quidrex/DSDeaths
project.
  - If the game gets patched, reading may stop; the panel then shows
    "Waiting for game". You can keep going with "Manual counting".
  - Elden Ring: Emberlog does NOT read memory while Easy Anti-Cheat (EAC) is
    running (ban risk). Start Elden Ring with EAC disabled (offline).
  - If the game is found but can't be read: right-click Baslat.bat >
    Run as administrator.
  - If DSDeaths.exe is running anyway and Emberlog can't read the game,
    DSDeaths.txt is used as a fallback.


2) Put these files in the same folder
-------------------------------------
  BossSayac.ps1
  Baslat.bat
  widget.html
  hedefler.html
  panel.html
  dil.js
  tema.css
  logo.svg

Before extracting the zip: right-click the zip > Properties > tick "Unblock"
at the bottom > OK. (Windows sometimes blocks downloaded files.)


3) Every stream
---------------
  a) Start the game (Dark Souls, DS2, DS3, Sekiro or Elden Ring) and load
     your character.
  b) Double-click Baslat.bat.
     Keep the black window OPEN for the whole stream (you can minimize it).
  c) Open OBS (AFTER Baslat.bat; if you opened it first, right-click the
     sources > Refresh).

  Keys (work in-game too, can be changed from the panel):
    F10 = Open the boss panel (opens in your browser)
    F9  = Boss defeated: the death counter goes back to 0, the boss marked
          "Fighting" gets a ✓, and the next boss becomes "Fighting"
    F8  = manual +1
    F7  = manual -1  (to fix a wrong count)


4) Boss panel (F10)
-------------------
  - Death counter mode: "Per boss" (resets on each boss), "Stream total"
    (doesn't reset when a boss is defeated, includes +1/-1) or "Game total"
    (the overall total read from the game). The counter in the panel and the
    widget on stream change right away.
  - Reset stream: sets only the stream total to 0 and keeps the boss list.
    The finished stream is saved to the stream history.
  - Adding bosses & templates: add bosses by hand, or load ready-made boss
    templates (base game + DLC) for every supported game (Dark Souls /
    Remastered, Dark Souls II / SotFS, Dark Souls III, Sekiro, Elden Ring)
    in one click. Search/filter, and reorder with drag-and-drop.
  - Buttons next to each boss:
      ▶ Fighting   ✓ Defeated (strikes it through)   ✗ Failed   ↺ Clear mark
      ↑ ↓ change order    🗑 delete
  - Double-click a name: rename it
  - Appearance: themes for each game group (Dark Souls / Sekiro / Elden Ring),
    widget title, showing the active boss name, boss timer and the OBS list
    limit.
  - OBS links: tick the options, press Copy and paste the link into OBS.
  - Hotkeys: press "Change", then press the new key (Ctrl/Shift/Alt combos
    work too). Besides the default F9/F8/F7/F10 you can bind extra actions
    such as boss failed, next/previous boss, reset boss counter, counter
    mode and switching themes. Remove a binding with ✕.
  - Stats: deadliest bosses, deaths by game, stream history and the
    end-of-stream summary card (download as PNG or copy as text).
  - The list is saved and isn't lost when the program is closed and reopened.

  Tip: mark the first boss as "Fighting" with ▶. After that, just press F9
  each time you beat a boss: the list moves on by itself and the number of
  deaths it took is written next to it.


5) Auto boss detection
----------------------
  The counter reads the boss name above the health bar with Windows' text
  recognition (OCR), and when it matches a boss in your list, that boss
  becomes "Fighting" automatically.
  - Settings: Panel > Appearance > Auto boss detection
  - The game language must be English, and the English OCR language pack
    must be installed in Windows.
  - Screenshots are NEVER written to disk; only the last captured strip is
    kept in memory.
  - "Capture source": Automatic (game window), a whole screen, or a window
    you pick from the list (e.g. brave). The choice is saved by program name.
  - "Fullscreen capture" (experimental): works like OBS's display capture and
    fixes the black image problem in true fullscreen games.
  - "Auto-mark boss when defeated" is experimental and off by default.


6) Add to your stream (first time only)
---------------------------------------
  Add two Browser Sources in OBS / Streamlabs:

    Death counter : http://localhost:8787/widget      (500 x 200)
    Boss list     : http://localhost:8787/hedefler    (450 x 500)

  To hide death counts in the list: http://localhost:8787/hedefler?olum=0
  To hide the timer: ?sure=0   |   For a scrolling window limit: ?limit=7
  To lock a single widget to one mode: ?mod=boss | ?mod=oturum | ?mod=toplam
    (boss = per boss, oturum = stream total, toplam = game total)
  To force the active boss name on the widget: ?boss=1 | ?boss=0

  Note: these pages only work while Baslat.bat is running.


Troubleshooting
---------------
- Nothing on screen: check that the Baslat.bat window is open.
- If the dot in the top left of the panel is red, the counter isn't running.
- To reset everything (including the list), delete sayac_durum.json in the
  same folder.
