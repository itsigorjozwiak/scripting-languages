# Języki skryptowe

## Wieloprocesowy serwer TCP, klient sieciowy oraz zarządzanie procesem w tle w Bashu

### Zadanie SHELL06

Napisz zestaw trzech współpracujących skryptów w powłoce Bash (`server.sh`, `client.sh`, `control.sh`), realizujących prosty serwer sieciowy TCP z trwałą pamięcią stanu, klienta testowego oraz narzędzie do zarządzania cyklem życia procesu w tle.

1. **Serwer TCP i obsługa protokołu (`server.sh`)**
  - Uruchamia nasłuch na gnieździe sieciowym TCP (domyślnie port `6789` lub wskazany przełącznikiem `-p` parsowanym przez `getopts`) z wykorzystaniem narzędzia `socat` (`TCP-LISTEN`, `reuseaddr`, `fork`, `max-children=1`).
  - Realizuje prosty protokół tekstowy oparty na znaku nowej linii (`LF`): obsługuje żądania odczytu (`?`) oraz inkrementacji (`INC`), utrwalając stan licznika w pliku `counter.txt` w katalogu skryptu niezależnie od bieżącej ścieżki uruchomienia.

2. **Zarządzanie cyklem życia procesu i obsługa sygnałów (`control.sh`)**
  - Implementuje polecenia `start`, `stop`, `restart` oraz `status`, uruchamiając serwer jako proces w tle i śledząc jego identyfikator w pliku `server.pid` wraz z weryfikacją aktywności procesu (`kill -0`).
  - Obsługuje sygnały systemowe (`SIGTERM`, `SIGINT`, `trap`), zapewniając poprawne zamykanie procesu nadrzędnego oraz potomnego procesu nasłuchującego `socat` bez pozostawiania nieaktualnych plików PID.

3. **Konfiguracja środowiskowa i klient sieciowy (`client.sh`)**
  - Wyznacza port docelowy zgodnie z ustaloną hierarchią priorytetów: argument wiersza poleceń, plik konfiguracyjny użytkownika (`~/.config/server.conf`) oraz wartość domyślna (`6789`).
  - Realizuje komunikację sieciową po protokole TCP z użyciem narzędzia `netcat` (`nc`), wykonując w trybie `test1` sekwencję sześciu zapytań w osobnych połączeniach i wypisując odpowiedzi serwera.

4. **Walidacja dostępności portu i separacja strumieni (`stdout` / `stderr`)**
  - Wykrywa zajętość portu przy próbie uruchomienia nasłuchu i w razie konfliktu zwraca niezerowy kod wyjścia (`exit code`) wraz z komunikatem diagnostycznym `Port XXXX is unavailable` na `stderr`.
  - Ściśle rozdziela dane wynikowe na standardowym wyjściu (`stdout` — wyłącznie numer PID lub odpowiedzi protokołu) od komunikatów błędów na `stderr`, gwarantując pełną kompatybilność z testami automatycznymi.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
