--wczytanie środowiska
USE Northwind;
GO

--zadanie 1
/*Napisz wyzwalacz, który zapobiegnie usunięciu rekordu z tabeli Products, jeśli dany
produkt został już przypisany do jakiegokolwiek zamówienia w tabeli Order Details.
Wyzwalacz powinien używać RAISERROR i ROLLBACK TRANSACTION, aby cofnąć
operację usunięcia i wyświetlić komunikat o błędzie.*/

--zadanie 2
/*Napisz wyzwalacz, który będzie rejestrować wszystkie zmiany danych klientów w tabeli
Customers. Wyzwalacz powinien tworzyć zapis w tabeli Customer_Changes_Log, która
zawiera następujące kolumny:
• CustomerID – identyfikator klienta,
• OldName – poprzednia nazwa klienta,
• NewName – nowa nazwa klienta,
• ChangeDate – data zmiany*/