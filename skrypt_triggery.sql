-- Cwiczenia 6
-- załadownaie środowiska
USE Northwind;
GO

-- zadanie 1
/*Napisz wyzwalacz uniemożliwiający dopisanie rekordu do tabeli Categories (użyj RAISERROR i 
ROLLBACK TRANSACTION) 
a) Wersja AFTER INSERT 
b) Wersja INSTEAD OF INSERT*/

-- ad.a.
CREATE OR ALTER TRIGGER t_z1_a
ON Categories
AFTER INSERT
AS
BEGIN
    -- zgłoszenie błędu
    RAISERROR ('Błąd: dodawanie nowych rekordów do tabeli jest zabronione.', 16, 1);
    
    -- wycofanie transakcji
    ROLLBACK TRANSACTION;
END;
GO

-- sprawdzenie
INSERT INTO Categories(CategoryName)
VALUES('test');
GO

-- ad.b.
CREATE OR ALTER TRIGGER t_z1_b
ON Categories
INSTEAD OF INSERT
AS
BEGIN
    -- zgłoszenie błędu
    RAISERROR ('Błąd: dodawanie nowych rekordów do tabeli jest zabronione.', 16, 1);
END;
GO

-- zadanie 2
/*Utwórz w bazie danych Northwind tabelę Products_log (zawierającą kolumny Nr INT 
IDENTITY(1,1), Data DATETIME oraz Uwagi NVARCHAR(255)) i napisz wyzwalacz, który będzie 
do niej dodawał jeden rekord przy każdej aktualizacji tabeli products. */
CREATE TABLE Products_log
(
    Nr INT IDENTITY(1,1) PRIMARY KEY,
    Data DATETIME,
    Uwagi NVARCHAR(255)
);
GO

CREATE OR ALTER TRIGGER t_z2
ON Products
AFTER UPDATE
AS
BEGIN
    INSERT INTO Products_log (Data, Uwagi)
    VALUES (GETDATE(), 'Zaktualizowano rekord tabeli');
END;
GO

-- sprawdzenie czy trigger działa
UPDATE Products
SET UnitsInStock = UnitsInStock + 1
WHERE ProductID = 1;
GO

SELECT * FROM Products_log;
GO

-- zadanie 3
/*Zmodyfikuj wyzwalacz z zadania 2 tak, aby reagował tylko w przypadku zmiany ceny.*/
CREATE OR ALTER TRIGGER t_z3
ON Products
AFTER UPDATE
AS
BEGIN
    -- warunek dla ceny
    IF UPDATE(UnitPrice)
    BEGIN
        INSERT INTO Products_log (Data, Uwagi)
        VALUES (GETDATE(), 'Zaktualizowano cenę produktu');
    END
END;
GO

-- sprawdzenie czy trigger działa
UPDATE Products
SET UnitPrice = UnitPrice + 1
WHERE ProductID = 1;
GO

SELECT * FROM Products_log;
GO

-- zadanie 4
/*Zmodyfikuj wyzwalacz oraz tabelę Products_log tak, aby zapamiętywana była informacja o 
starej cenie (tylko o starej cenie, nowej nie).*/
-- dodanie ceny do tabeli logów
ALTER TABLE Products_log
ADD StaraCena MONEY;
GO

-- definiowanie triggera
CREATE OR ALTER TRIGGER t_z4
ON Products
AFTER UPDATE
AS
BEGIN
    IF UPDATE(UnitPrice)
    BEGIN
        INSERT INTO Products_log (Data, Uwagi, StaraCena)
        SELECT 
            GETDATE(), 
            'Zaktualizowano cenę produktu', 
            d.UnitPrice
        FROM deleted d
        JOIN inserted i ON d.ProductID = i.ProductID
        WHERE d.UnitPrice <> i.UnitPrice; 
    END
END;
GO

-- weryfikacja czy trigger działa
UPDATE Products
SET UnitPrice = UnitPrice + 1
WHERE ProductID = 1;
GO

SELECT * FROM Products_log;
GO


-- zadanie 5
/*Zmodyfikuj wyzwalacz oraz tabelę Products_log tak, aby zapamiętywana była informacja o 
starej cenie i nowej cenie.*/
-- dodanie kolumny do tabeli na nową cenę
ALTER TABLE Products_log
ADD NowaCena MONEY;
GO

-- definiowanie triggera
CREATE OR ALTER TRIGGER t_z5
ON Products
AFTER UPDATE
AS
BEGIN
    IF UPDATE(UnitPrice)
    BEGIN
        INSERT INTO Products_log (Data, Uwagi, StaraCena, NowaCena)
        SELECT 
            GETDATE(), 
            'Zaktualizowano cenę produktu', 
            d.UnitPrice,
            i.UnitPrice
        FROM deleted d
        JOIN inserted i ON d.ProductID = i.ProductID
        WHERE d.UnitPrice <> i.UnitPrice; 
    END
END;
GO

-- weryfikacja czy trigger działa
UPDATE Products
SET UnitPrice = UnitPrice + 1
WHERE ProductID = 1;
GO

SELECT * FROM Products_log;
GO

-- zadanie 6
/*Napisz wyzwalacz, który po dopisaniu wierszy do tabeli [Order Details] wstawi poprawną 
cenę do tych wierszy.  
Wskazówka: Należy napisać wyzwalacz typu INSTEAD OF, który zamiast dopisania wierszy do 
[Order Details] dopisze dane z wykorzystaniem złączenia tabel INSERTED i Products. Przy 
testach można dopisywać nowe produkty np. do zamówienia nr 10248.*/

CREATE OR ALTER TRIGGER t_z6
ON [Order Details]
INSTEAD OF INSERT
AS
BEGIN
    -- wstawienie danych do docelowej tabeli z poprawną ceną
    INSERT INTO [Order Details] (OrderID, ProductID, UnitPrice, Quantity, Discount)
    SELECT 
        i.OrderID, 
        i.ProductID, 
        p.UnitPrice,    -- pobranie poprawnej ceny
        i.Quantity, 
        i.Discount
    FROM inserted i
    JOIN Products p ON i.ProductID = p.ProductID;
END;
GO

-- sprawdzenie wyzwalacza
INSERT INTO [Order Details] (OrderID, ProductID, UnitPrice, Quantity, Discount)
VALUES (10248, 12, 0, 5, 0); -- rekord z błędną ceną

SELECT * FROM [Order Details] WHERE OrderID = 10248
SELECT p.UnitPrice FROM [Products] p WHERE ProductID = 12

-- zadanie 7
/*Utwórz kopię tabeli Products, nazwij ją Product2 i dodaj do niej kolumny Login typu 
NVARCHAR(128) oraz LastModified typu DATETIME.
Proszę napisać wyzwalacz, który automatycznie wpisze odpowiednie dane do kolumn Login i 
LastModified w tabeli. Wyzwalacz ma działać po aktualizacji (rekordów) w tabeli Products2 i 
ma do kolumny Login wpisać login osoby, która przeprowadziła aktualizację rekordów w 
tabeli (można to uzyskać wykorzystując funkcję SUSER_SNAME()) a do kolumny LastModified 
wpisać datę i godzinę, kiedy modyfikacja została wykonana (można wykorzystać funkcję 
GETDATE()). 
*/
-- kopia tabeli
SELECT * INTO Products5 FROM Products 
ALTER TABLE Products5 ADD PRIMARY KEY (ProductId) 
ALTER TABLE Products  
ADD Login NVARCHAR(128), LastModified DATETIME;
GO

SELECT * FROM Products5;
GO

-- wyzwalacz
CREATE TRIGGER t_z7
ON Products5
AFTER UPDATE
AS
BEGIN
UPDATE p
    SET 
        p.Login = SUSER_SNAME(),
        p.LastModified = GETDATE()
    FROM Products5 p
    JOIN inserted i ON p.ProductID = i.ProductID;
END;
GO

-- weryfikacja
UPDATE Products5
SET UnitPrice = UnitPrice + 1.50
WHERE ProductID = 1;
GO

SELECT ProductID, ProductName, UnitPrice, Login, LastModified
FROM Products5
WHERE ProductID = 1;
GO

-- Zadanie 8
/*Proszę napisać wyzwalacz, który zmodyfikuje pole UnitsInStock w tabeli Products po 
dopisaniu wiersza (wierszy) do tabeli [Order Details]. Mamy zatem modyfikować ilość towaru 
w magazynie, na podstawie danych z zamówienia. 
Jednocześnie wyzwalacz ma wycofać transakcję, gdyby wśród nowo dopisanych zdaniem 
INSERT wierszy w [Order Details] w kolumnie Quantity była wartość większa niż liczba sztuk 
w magazynie (czyli UnitsInStock).*/

