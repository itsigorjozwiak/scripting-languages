# Języki skryptowe

## Import danych CSV do relacyjnej bazy danych SQLite z użyciem DBI w Perlu

### Zadanie PERL04

Skrypt `perl04.pl` w języku Perl realizuje prosty potok ETL w środowisku Linux CLI: wczytuje pliki CSV z argumentów `@ARGV`, tworzy relacyjną bazę danych `SQLite` w pliku `database.db` i wykonuje analityczne zapytanie `SQL`.

1. **Parsowanie plików CSV i dynamiczny schemat bazy SQL**
   - Usuwa poprzedni plik `database.db` przez `unlink`, a nazwę tabeli wyznacza ze ścieżki pliku za pomocą modułu `File::Basename` i funkcji `basename`, odcinając katalog oraz rozszerzenie `.csv`.
   - Normalizuje końce linii `LF` i `CRLF` przez `chomp` oraz wyrażenia regularne, pomija puste pliki i wiersze, dzieli pola funkcją `split` z zachowaniem pustych wartości na końcu i dobiera typy `INTEGER UNIQUE`, `DATE`, `INTEGER` lub `TEXT` dla `CREATE TABLE`.

2. **Ładowanie danych przez prepared statements i transakcje bazodanowe**
   - Łączy się z bazą przez interfejs `DBI` oraz sterownik `DBD::SQLite` z aktywną obsługą błędów `RaiseError` i trybem `AutoCommit`.
   - Wszystkie rekordy zapisuje przez `prepared statements` z placeholderami `?`, chroniąc zapytania przed `SQL injection`, a wstawianie wierszy z jednego pliku zamyka w pojedynczej transakcji przez `begin_work` i `commit`.

3. **Agregujące zapytania SQL i formatowanie wyniku**
   - Po ponownym otwarciu pliku `database.db` łączy tabele `employees`, `user_data` oraz `salaries` klauzulą `JOIN`, sumuje pensje funkcją `SUM` z grupowaniem `GROUP BY` i sortuje wyniki przez `ORDER BY` malejąco po kwocie oraz rosnąco po adresie email.
   - Ogranicza wynik parametryzowaną klauzulą `LIMIT ?` do czterech rekordów, odczytuje wiersze przez `fetchrow_array` i wypisuje je na standardowe wyjście `stdout` w ustalonym formacie tekstowym.

4. **Standardy kodu i obsługa błędów w środowisku Linux**
   - Używa przenośnego nagłówka shebang `#!/usr/bin/env perl`, kontroli składni i zakresu zmiennych przez `use strict` oraz `use warnings`, a błędy otwarcia plików przerywa przez `die`.
   - Zamyka uchwyty plików i połączenia z bazą przez `close` oraz `disconnect`, co ułatwia utrzymanie spójności danych i stabilne działanie w testach automatycznych.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
