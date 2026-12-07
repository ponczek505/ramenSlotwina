USE ramen_japan;

ALTER TABLE orders
    MODIFY status ENUM('Nowe', 'W przygotowaniu', 'W drodze', 'Dostarczone', 'Anulowane')
    NOT NULL DEFAULT 'Nowe';
