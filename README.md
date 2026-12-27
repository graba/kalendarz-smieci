# kalendarz-smieci

Harmonogram odbioru odpadów (Gmina Lesznowola, zabudowa jednorodzinna) jako subskrybowany kalendarz.

- `harmonogram.json` – terminy dla każdej frakcji + link do źródłowego PDF gminy
- `generate.py` – generuje `smieci.ics` (wydarzenia całodniowe, przypomnienie o 21:00 dzień wcześniej)
- `smieci.ics` – plik do subskrypcji:
  `webcal://raw.githubusercontent.com/graba/kalendarz-smieci/main/smieci.ics`

Aktualizowane automatycznie raz w tygodniu, gdy gmina opublikuje nowy lub zmieniony harmonogram.

## Ekran na lodówkę (Kindle)

`index.html` – prosta strona pod przeglądarkę Kindle (GitHub Pages): duży napis z najbliższym odbiorem
(„JUTRO” / „DZIŚ” na czarnym tle) i lista kolejnych terminów. Odświeża się co godzinę.
Adres: https://graba.github.io/kalendarz-smieci/

## Kindle na lodówce (jailbreak + KUAL)

- `render_kindle.py` – generuje `kindle/RRRR-MM-DD.png` (600×800) na każdy dzień oraz `kindle/brak.png`.
  Obrazek dnia D pokazuje najbliższy odbiór od D+1 („JUTRO …” na czarnym tle) i kolejne terminy.
- `kindle-ext/smieci/` – dodatek do KUAL. Folder `smieci` kopiuje się do `extensions` na Kindle'u.
  Menu „Ekran smieci”: „Test” pokazuje obrazek raz, „Start” wyłącza interfejs Kindle'a
  i odświeża obrazek co godzinę. Wyjście: przytrzymanie przycisku zasilania ok. 40 s. Log: `extensions/smieci/log.txt`.

Po zmianie `harmonogram.json`: `python3 generate.py && python3 render_kindle.py`.
