# Języki skryptowe

## Przetwarzanie danych tabelarycznych (TSV) i parsowanie konfiguracji JSON w Bashu

### Zadanie SHELL05

Napisz skrypt `report` w powłoce Bash (`./report WYNIKI_TSV KONFIG_JSON`), który automatyzuje generowanie raportów statystycznych na podstawie danych tabelarycznych (`TSV`) oraz pliku konfiguracyjnego (`JSON`), wykorzystując narzędzia uniksowe dopasowane do struktury przetwarzanych danych.

1. **Parsowanie i walidacja konfiguracji (`jq`)**
   - Wykorzystuje narzędzie `jq` (`jq -er`, `jq -e`) do niezawodnego odczytu progu zaliczenia (`passing_score`) oraz listy docelowych grup (`groups`), zapewniając pełną niezależność od formatowania, białych znaków i kolejności kluczy w pliku JSON.
   - Weryfikuje poprawność składniową dokumentu JSON oraz typy danych (wartość numeryczna, tablica), odrzucając uszkodzone lub niekompletne pliki konfiguracyjne przed uruchomieniem przetwarzania.

2. **Przetwarzanie strumieniowe i agregacja danych (`awk`)**
   - Wykorzystuje `awk` z jawnie zdefiniowanym separatorem tabulatora (`-F '\t'`) oraz przekazywaniem parametrów (`-v`) do filtrowania rekordów i agregacji statystyk (liczba studentów, zdawalność, średnia arytmetyczna) przy użyciu tablic asocjacyjnych.
   - Zachowuje dokładną kolejność raportowanych grup zdefiniowaną w konfiguracji `JSON`, pomijając nadmiarowe rekordy z pliku `TSV` oraz poprawnie obsługując grupy bez wyników.

3. **Bezpieczna obsługa strumieni i walidacja wejścia**
   - Przetwarza nazwy grup zawierające wielokrotne spacje i znaki specjalne za pomocą potoków (`pipe`) oraz pętli `while IFS= read -r`, bez polegania na *process substitution* (`/dev/fd`).
   - Weryfikuje liczbę argumentów wywołania oraz uprawnienia do odczytu plików wejściowych, kierując komunikaty o błędach wyłącznie na standardowe wyjście błędów (`stderr`) wraz z odpowiednimi kodami wyjścia.

4. **Deterministyczne formatowanie raportu (`stdout`)**
   - Wymusza standardowe środowisko lokalizacyjne (`LC_ALL=C`) w celu zapewnienia spójnego formatowania liczb zmiennoprzecinkowych (kropka dziesiętna) niezależnie od ustawień systemowych.
   - Generuje czysty raport tekstowy na standardowe wyjście (`stdout`) za pomocą `printf` (zaokrąglając średnią do dwóch miejsc po przecinku), zachowując spójną separację bloków bez nadmiarowych pustych linii na końcu wyjścia.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
