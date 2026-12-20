# Języki skryptowe

## Parsowanie plików XLSX i eksport do CSV (moduł w Perlu)

### Zadanie PERL03

Moduł `Modul.pm` oraz skrypt sterujący `main.pl` (`./main.pl plik.xlsx plik.csv n m`) w języku Perl realizujące proces ETL (*Extract, Transform, Load*) w środowisku Linux (`CLI`): wczytywanie wieloarkuszowych plików Excel (`XLSX`) przez zewnętrzny moduł z `CPAN`, agregację danych liczbowych w macierzy dwuwymiarowej oraz serializację wyniku do formatu `CSV`.

1. **Architektura modułowa, przestrzeń nazw (`package`) i enkapsulacja stanu (`Modul.pm`)**
   - Definiuje wielokrotnego użytku moduł Perla (`package Modul;`) zakończony wartością logiczną `1;` wymaganą przez mechanizm `use` w czasie kompilacji oraz objęty rygorystyczną kontrolą jakości kodu (`use strict`, `use warnings`).
   - Stosuje enkapsulację (*encapsulation*) i zakres leksykalny (*lexical scope*): przechowuje macierz i jej wymiary w prywatnych zmiennych modułu (`my @array`, `my ($rows, $cols)`), udostępniając stan wyłącznie przez publiczne API (`init`, `addReadXLS`, `saveCSV`).
   - Zachowuje pełną niezależność od warstwy wywołania (brak odczytu `@ARGV`, brak `exit` i czyste `stdout`), dzięki czemu moduł integruje się bez modyfikacji z zewnętrznym środowiskiem testowym (*automated test harness*).

2. **Parsowanie plików `XLSX` (`CPAN`), interfejs obiektowy (`OOP`) i agregacja danych (`addReadXLS`)**
   - Wykorzystuje nowoczesny, utrzymywany moduł z repozytorium `CPAN` — `Spreadsheet::ParseXLSX` (zarządzanie zależnościami w środowisku uniksowym m.in. przez `local::lib` bez uprawnień `root`) — operujący na obiektowym modelu danych (`OOP`) kompatybilnym ze `Spreadsheet::ParseExcel` (`new()`, `parse()`, `worksheets()`, `get_cell()`, `unformatted()`).
   - Iteruje po wszystkich zakładkach skoroszytu (*worksheets*) i wycina wyłącznie obszar `n × m` z lewego górnego rogu arkusza (`0 .. n-1`, `0 .. m-1`), ignorując komórki poza zakresem i wykonując kumulatywne sumowanie (`+=`) w kolejnych wywołaniach funkcji.
   - Pobiera surowe wartości liczbowe metodą `unformatted()` zamiast sformatowanej reprezentacji tekstowej (`value()`), odporne na formatowanie wyświetlania w arkuszu (np. procenty czy separatory tysięcy).

3. **Zarządzanie strukturami 2D (`list of lists`), kontekst listowy i serializacja `CSV` (`init`, `saveCSV`)**
   - Reprezentuje macierz jako tablicę referencji do tablic (*list of lists*) z niezależną alokacją nowego wiersza (`\@row`) w każdej iteracji — eliminując błąd współdzielonych referencji (*reference aliasing*) — oraz jawnym czyszczeniem stanu (`@array = ()`) przy ponownej inicjalizacji do mniejszych wymiarów.
   - Bezpiecznie odbiera parametry podprogramów w kontekście listowym (`my ($n, $m) = @_;`, `my ($filename) = @_;`) z wykorzystaniem `@_`, unikając błędów kontekstu skalarnego.
   - Realizuje deterministyczną serializację danych (`data serialization`) do pliku `CSV` przy użyciu leksykalnych deskryptorów plików (`open`, `close`), dereferencji tablicowej (`@$row`) i funkcji `join`: separator średnikowy (`;`), brak cudzysłowów oraz spójne zakończenia linii `LF` (`\n`).

4. **Interfejs `CLI`, obsługa błędów (*error handling*) i przypadki brzegowe (*edge cases*)**
   - Zapewnia przenośność skryptu `main.pl` w systemach uniksowych (Linux, macOS, BSD) poprzez nagłówek *shebang* (`#!/usr/bin/env perl`) oraz jawną konfigurację ścieżki wyszukiwania modułów (`@INC`) za pomocą `use lib '.'` i `use Modul`.
   - Waliduje liczbę argumentów linii poleceń (`@ARGV`), istnienie pliku wejściowego (`-e`), poprawność wyniku parsowania (`defined $workbook`) oraz operacje dyskowe (`I/O`), raportując błędy na `stderr` i przerywając wykonanie (`die`, `$!`).
   - Bezpiecznie obsługuje przypadki brzegowe: puste arkusze, brakujące lub puste komórki (`defined $cell`, `defined $val && $val ne ''`), arkusze mniejsze lub większe od `n × m` oraz wielokrotne dodawanie plików bez generowania ostrzeżeń środowiska uruchomieniowego.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
