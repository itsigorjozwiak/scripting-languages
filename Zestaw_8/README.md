# Języki skryptowe

## Równoległe przetwarzanie zadań przez kolejkę FIFO i synchronizacja licznika przez `flock`

### Zadanie SHELL08

Napisz skrypt `queue-counter` w powłoce Bash (`./queue-counter TASKS WORKERS COUNTER_FILE LOG_FILE OPERATION_FILE`), który realizuje wieloprocesowe przetwarzanie zadań z wykorzystaniem komunikacji międzyprocesowej (IPC), nazwanych potoków FIFO oraz blokad plików chroniących sekcję krytyczną.

1. **Komunikacja międzyprocesowa (`IPC`) i kolejka zadań `FIFO`**
   - Tworzy unikalną nazwaną kolejkę FIFO (`mktemp -u`, `mkfifo`) i uruchamia w tle określoną liczbę procesów roboczych (`WORKERS`).
   - Proces główny otwiera potok na dedykowanym deskryptorze pliku (`exec 3>`), odczytuje zadania z pliku `TASKS` (pomijając puste linie) i przekazuje je w formacie `TASK_ID<TAB>VALUE` z numeracją `TASK_ID` indeksowaną od `0`.
   - Po wysłaniu wszystkich zadań rozsyła po jednym komunikacie `STOP` dla każdego workera, zamyka deskryptor zapisu i oczekuje na zakończenie wszystkich procesów potomnych poleceniem `wait`.

2. **Synchronizacja współbieżnego dostępu (`flock`) i sekcja krytyczna**
   - Wykorzystuje dodatkową blokadę odczytu (`flock`) na deskryptorze kolejki FIFO, zapobiegając przeplataniu i dzieleniu linii między wieloma równoległymi czytelnikami.
   - Chroni całą sekcję krytyczną doradczą blokadą pliku (`COUNTER_FILE.lock`), obejmującą odczyt bieżącego stanu licznika, wywołanie funkcji `calculate_counter`, zapis nowej wartości oraz dopisanie wpisu do dziennika zdarzeń (`LOG_FILE`).
   - Eliminuje ryzyko wyścigów (`race condition`) i utraconych aktualizacji nawet przy równoległej modyfikacji licznika przez procesy zewnętrzne korzystające z tego samego pliku blokady.

3. **Atomowy zapis stanu i rejestrowanie zdarzeń (`$BASHPID`)**
   - Realizuje odporny na przerwania zapis nowej wartości licznika poprzez utworzenie pliku tymczasowego (`mktemp`) w katalogu docelowym i atomową podmianę poleceniem `mv`.
   - Dopisuje do pliku `LOG_FILE` ustrukturyzowane rekordy `PID<TAB>TASK_ID<TAB>VALUE<TAB>OLD<TAB>NEW`, wykorzystując zmienną `$BASHPID` do precyzyjnej identyfikacji procesów roboczych działających w podpowłokach.

4. **Dynamiczne ładowanie operacji (`source`), walidacja i sprzątanie zasobów (`trap`)**
   - Waliduje liczbę i poprawność argumentów wywołania, prawa odczytu plików wejściowych oraz dynamicznie wczytuje zewnętrzny plik `OPERATION_FILE` poleceniem `source`, weryfikując obecność funkcji `calculate_counter` (`declare -F`).
   - Rejestruje procedury obsługi sygnałów (`trap` dla `EXIT`, `INT`, `TERM`, `HUP`), gwarantując zamknięcie deskryptorów, zakończenie procesów potomnych oraz usunięcie kolejki FIFO i plików tymczasowych w razie błędu lub przerwania pracy.
   - Zachowuje całkowicie czyste standardowe wyjście (`stdout`), kierując wszystkie komunikaty diagnostyczne i błędy wyłącznie na `stderr`.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
