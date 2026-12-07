# Języki skryptowe

## Przetwarzanie strumieni tekstowych, struktury danych i operacje macierzowe w Perlu

### Zadanie PERL01

Zestaw trzech skryptów w języku Perl (`prob01.pl`, `prob02.pl`, `prob03.pl`) realizujących operacje na strukturach danych, strumieniowe przetwarzanie tekstu ze standardowego wejścia oraz obliczenia na macierzach wczytywanych z plików w środowisku Linux (`CLI`).

1. **Manipulacja tablicami, konteksty oraz kodowanie znaków (`prob01.pl`)**
    - Wykorzystuje rygorystyczną kontrolę składni i zakresu zmiennych (`use strict`, `use warnings`) oraz konfigurację strumieni wielobajtowych (`use utf8`, `binmode`), zapewniając poprawne przetwarzanie polskich znaków w kodowaniu `UTF-8`.
    - Realizuje operacje na tablicach (`push`, `pop`, indeksowanie), wykorzystuje wycinki tablicowe (*array slices*) oraz świadomie zarządza kontekstem listowym i skalarnym (`scalar`).

2. **Strumieniowa agregacja danych i tablice asocjacyjne (`prob02.pl`)**
    - Przetwarza dane wejściowe ze standardowego wejścia (`STDIN`) lub plików podanych jako argumenty wywołania za pomocą operatora diamentowego (`<>`) wraz z czyszczeniem znaków nowej linii (`chomp`).
    - Wykorzystuje tablice asocjacyjne (*hashes*) do zliczania częstości wystąpień elementów, a następnie deterministycznie sortuje klucze (`sort keys`) przed wypisaniem wyniku na standardowe wyjście (`stdout`).

3. **Referencje, macierze i obsługa plików (`prob03.pl`)**
    - Wczytuje dane liczbowe ze wskazanych w linii poleceń (`@ARGV`) plików wejściowych z wykorzystaniem bezpiecznych deskryptorów plików (`open`, `close`) oraz podziału rekordów (`split`).
    - Reprezentuje macierze jako listy referencji do tablic (*list of lists*), przeprowadza mnożenie macierzy i zapisuje wynik do pliku wyjściowego z precyzyjnym formatowaniem liczb zmiennoprzecinkowych (`sprintf`).

4. **Walidacja wejścia i standardy skryptowe w środowisku Linux**
    - Zapewnia przenośność skryptów w systemach uniksowych poprzez odpowiedni nagłówek *shebang* (`#!/usr/bin/env perl`) oraz weryfikację składniową (`perl -c`).
    - Kontroluje liczbę argumentów wywołania (`@ARGV`) i poprawność operacji dyskowych, przerywając działanie z komunikatem diagnostycznym (`die`, `$!`) w przypadku błędów wejścia/wyjścia.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
