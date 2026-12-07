# Ramen Japan

Mały, działający prototyp sklepu z ramenem i dostawą na Słotwinę. Aplikacja używa PHP, MySQL, sesji i klasycznego HTML/CSS.

## Funkcje

- Rejestracja, logowanie i wylogowanie; hasła są zapisywane przez `password_hash()`, a sprawdzane przez `password_verify()`.
- Menu dostępne po zalogowaniu; zamówienie dania z podaniem ilości, adresu i numeru telefonu.
- Historia zamówień i status widoczne wyłącznie dla zalogowanego właściciela.
- Edycja adresu i telefonu oraz anulowanie zamówienia o statusie „Nowe”.
- Serwer dopuszcza edycję i anulowanie wyłącznie własnych zamówień ze statusem „Nowe”; pozostałe próby są odrzucane bez zmiany danych.
- Walidacja formularzy w przeglądarce i na serwerze, tokeny CSRF, zapytania PDO z parametrami oraz sesje z ochroną `HttpOnly` i `SameSite`.
- Cena i suma zamówienia są pobierane/obliczane po stronie serwera. Zapis zamówienia i jego pozycji odbywa się w transakcji.

## Uruchomienie lokalne (XAMPP)

1. Skopiuj folder `PiotrFrderykRamen` do `C:\xampp\htdocs\`.
2. Uruchom Apache i MySQL w XAMPP.
3. Otwórz phpMyAdmin (`http://localhost/phpmyadmin`), wybierz **Import** i zaimportuj plik `database.sql`. Tworzy on bazę `ramen_japan`, tabele i przykładowe menu.
4. Otwórz `http://localhost/PiotrFrderykRamen/`.
5. Załóż konto przez formularz. Hasło musi mieć co najmniej 10 znaków.

Jeśli baza już istnieje, zaimportuj jednorazowo `migration_stage_iv.sql` w phpMyAdmin, aby dodać status „Anulowane”. Przy nowej bazie wystarczy import `database.sql`.

Domyślne połączenie jest przeznaczone dla lokalnego XAMPP (`root`, puste hasło). Można je zmienić zmiennymi środowiskowymi `RAMEN_DB_DSN`, `RAMEN_DB_USER` i `RAMEN_DB_PASSWORD`. Na serwerze produkcyjnym należy skonfigurować osobne konto bazy z ograniczonymi uprawnieniami i HTTPS.

## Kontrole bezpieczeństwa

- Żadna trasa menu ani historii nie renderuje danych bez zalogowanej sesji.
- Dane użytkownika są przypisywane do zamówienia z sesji, a zapytanie historii filtruje po `user_id`.
- Kwota pochodzi z aktualnej ceny w bazie, nie z formularza przeglądarki.
- Nieprawidłowe logowanie zwraca ogólny komunikat; zmiana identyfikatora zamówienia nie ujawnia zamówień innych klientów.
- Token CSRF jest wymagany przy każdym żądaniu zmieniającym stan (także wylogowaniu).
- Aktualizacja dostawy i anulowanie są warunkowymi zapisami sprawdzającymi jednocześnie identyfikator właściciela i status „Nowe”.

## Sprawdzenie przed prezentacją

1. Zarejestruj konto i sprawdź w phpMyAdmin, że `users.password_hash` nie zawiera hasła w postaci jawnej.
2. Spróbuj zarejestrować się ponownie tym samym e-mailem oraz zalogować z błędnym hasłem — formularz powinien pokazać komunikat błędu.
3. Wyloguj się i otwórz bezpośrednio `index.php?page=orders` — aplikacja powinna przekierować do logowania.
4. Zaloguj się, zamów ramen, a następnie potwierdź w historii nazwę dania, kwotę i status. Sprawdź też, że druga sesja użytkownika nie widzi tego zamówienia.

## Etap IV — testy ręczne i materiały do oddania

Wykonaj testy na działającej aplikacji na własnym koncie i uzupełnij kolumnę „Rzeczywisty wynik” własnymi obserwacjami. Nie wpisuj danych osobowych na zrzutach ekranu.

| Co sprawdzam? | Jakie kroki wykonuję? | Oczekiwany wynik | Rzeczywisty wynik |
|---|---|---|---|
| Pierwsza nowa funkcja — edycja danych dostawy. | Złóż zamówienie. W historii zmień adres i telefon, zapisz. | Komunikat o zapisaniu; nowe dane są widoczne przy zamówieniu. | Do uzupełnienia po teście. |
| Druga nowa funkcja — anulowanie zamówienia. | Anuluj zamówienie ze statusem „Nowe”. | Komunikat o anulowaniu; status zmienia się na „Anulowane”, a opcje edycji znikają. | Do uzupełnienia po teście. |
| Reguła — zamówienie o innym statusie. | W phpMyAdmin zmień status własnego zamówienia na „W przygotowaniu”, a następnie wyślij żądanie edycji lub anulowania. | Aplikacja wyświetla konkretny komunikat, a adres, telefon i status pozostają bez zmian. | Do uzupełnienia po teście. |
| Trwałość zapisu. | Zapisz nowe dane dostawy lub anuluj kolejne zamówienie, a następnie odśwież historię. | Po odświeżeniu widać zapisane dane i status. | Do uzupełnienia po teście. |

Do PDF/DOCX dołącz nazwę projektu, autorów, link do repozytorium i ostatniego commita oraz trzy własne podpisane zrzuty ekranu: edycja dostawy, anulowanie i odrzucona operacja. Dołącz też powyższą tabelę z uzupełnionymi rzeczywistymi wynikami.
