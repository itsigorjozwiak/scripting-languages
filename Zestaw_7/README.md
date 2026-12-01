# Języki skryptowe

## Monitorowanie zdarzeń systemu plików w czasie rzeczywistym (inotify)

### Zadanie SHELL07

Napisz skrypt `watcher` w powłoce Bash (`./watcher DIR COUNT`), który monitoruje wskazany katalog w czasie rzeczywistym za pomocą mechanizmu `inotify` i raportuje pojawienie się nowych lub zmodyfikowanych plików zwykłych.

1. **Monitorowanie systemu plików i obsługa zdarzeń (`inotify`)**
   - Wykorzystuje narzędzie `inotifywait` (`inotify-tools`) w trybie ciągłym do nasłuchiwania zdarzeń jądra Linux (`close_write`, `moved_to`, `delete_self`) bezpośrednio w obserwowanym katalogu (`DIR`), zastępując nieefektywny *polling*.
   - Reaguje wyłącznie na zakończenie zapisu lub atomowe przeniesienie pliku do katalogu, pomijając podkatalogi oraz pliki usunięte przed momentem odczytu (*race condition* — weryfikacja `[ -f ]`).

2. **Zarządzanie procesami potomnymi i obsługa sygnałów (`coproc`, `trap`)**
   - Uruchamia `inotifywait` jako współproces (`coproc`) z bezpośrednim śledzeniem jego identyfikatora `PID`, zapewniając niezawodne działanie również w kontenerach bez zamontowanego systemu plików `/proc`.
   - Sprząta zasoby przy wyjściu za pomocą pułapki `trap ... EXIT` (`kill`, `wait`), gwarantując brak osieroconych procesów w tle zarówno po osiągnięciu limitu `COUNT`, jak i po wykryciu usunięcia katalogu (`delete_self`).

3. **Bezpieczne parsowanie nazw plików i deduplikacja stanu**
   - Rozdziela rodzaj zdarzenia od nazwy pliku znakiem `/`, niedozwolonym w nazwach plików w systemie Linux, oraz odczytuje strumień przez `IFS= read -r`, zachowując spacje wiodące i końcowe, ukośniki wsteczne oraz znaki specjalne powłoki.
   - Śledzi ostatnio zaraportowane sumy kontrolne `MD5` (`md5sum`) w tablicy asocjacyjnej (`declare -A`) indeksowanej bezpiecznym kluczem szesnastkowym, filtrując ponowne zapisy identycznej treści.

4. **Walidacja wywołania i deterministyczny raport (`stdout` / `stderr`)**
   - Sprawdza poprawność argumentów wywołania `CLI` i zwraca właściwe kody wyjścia (`0` — sukces, `1` — błędne wywołanie, `2` — usunięcie obserwowanego katalogu), kierując komunikaty diagnostyczne wyłącznie na `stderr`.
   - Koduje nazwy plików bajt po bajcie w formacie szesnastkowym (`od`, `tr`), odczytuje rozmiar w bajtach (`stat`) i wypisuje na `stdout` raport rozdzielony tabulatorami bez zbędnych pustych linii.

Autorem zadania oraz materiałów pomocniczych, które wykorzystałem, wykonując zadanie, jest dr Mateusz Łącki.
