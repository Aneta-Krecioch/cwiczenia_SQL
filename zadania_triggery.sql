--wczytanie środowiska
USE Northwind;
GO

--zadanie 1
/*Napisz wyzwalacz, który zapobiegnie usunięciu rekordu z tabeli Products, jeśli dany
produkt został już przypisany do jakiegokolwiek zamówienia w tabeli Order Details.
Wyzwalacz powinien używać RAISERROR i ROLLBACK TRANSACTION, aby cofnąć
operację usunięcia i wyświetlić komunikat o błędzie.*/

CREATE OR ALTER TRIGGER t_1
ON [Products]
AFTER DELETE
AS
BEGIN
    IF EXISTS(
        SELECT *
        FROM [deleted] d
        JOIN [Order Details] od ON od.ProductID = d.ProductID
    )
    BEGIN
        RAISERROR('Wstrzymano usuwanie rekordu. Produkt dodany do zamówienia', 16, 1)
        ROLLBACK TRANSACTION
    END
END;
GO

--sprawdzenie jakie produkty występują w obu tabelach
SELECT p.ProductName, p.ProductID
FROM [Products] p
ORDER BY p.ProductID DESC;
GO

--sprawdzenie jakich produktów nie ma w tabeli Order Details
SELECT p.ProductID, p.ProductName
FROM [Products] p
LEFT JOIN [Order Details] od ON p.ProductID = od.ProductID
WHERE od.ProductID IS NULL;
GO

--nie ma takich produktów które nie zostały zamówione
--dlatego żeby sprawdzić czy trigger nie zadziała w takim przypadku
--trzeba dodać nowy produkt
INSERT INTO Products (ProductName)
VALUES ('Coco');
GO

--sprawdzenie czy insert zadziałało
SELECT * FROM Products p
WHERE p.ProductName = 'Coco';
GO

--zapytania testowe
--id 1-77 występują w obu tabelach
--id 78 tylko w produktach
DELETE FROM Products
WHERE ProductID = 74;
GO

--zadanie 2
/*Napisz wyzwalacz, który będzie rejestrować wszystkie zmiany danych klientów w tabeli
Customers. Wyzwalacz powinien tworzyć zapis w tabeli Customer_Changes_Log, która
zawiera następujące kolumny:
• CustomerID – identyfikator klienta,
• OldName – poprzednia nazwa klienta,
• NewName – nowa nazwa klienta,
• ChangeDate – data zmiany*/