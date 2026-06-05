--ćwiczenia 5

-- Załadownaie środowiska
USE Northwind;
GO

-- zadanie 1
/*Utwórz procedurę p_z1 (bez parametrów), która wyświetli nazwę produktu (ProductName) 
oraz cenę jednostkową (UnitPrice) z tabeli Products. Wszystkie rekordy powinny zostać 
wyświetlone. Wykonaj procedurę.*/
CREATE OR ALTER PROCEDURE p_z1
AS
BEGIN
    SELECT p.ProductName, p.UnitPrice
    FROM Products p
END;
GO

EXEC p_z1;
GO

-- zadanie 2
/*Utwórz funkcję f_z2 (bez parametrów), która wyświetli nazwę produktu (ProductName) oraz 
cenę jednostkową (UnitPrice) z tabeli Products. Wszystkie rekordy powinny zostać 
wyświetlone. Sprawdź działanie funkcji.*/
CREATE OR ALTER FUNCTION f_z2()
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, p.UnitPrice
    FROM Products p
);
GO

SELECT * FROM f_z2();
GO

-- zadanie 3
/*Utwórz procedurę p_z3, która wyświetli nazwę produktu (ProductName) oraz cenę 
jednostkową (UnitPrice) z tabeli Products. Tym razem jednak procedura powinna wyświetlić 
dane tylko tych produktów, których cena jednostkowa jest większa niż wartość parametru 
procedury. Wykonaj procedurę.*/
CREATE OR ALTER PROCEDURE p_z3
(@UnitPrice FLOAT)
AS
BEGIN
    SELECT p.ProductName, p.UnitPrice
    FROM Products p
    WHERE p.UnitPrice > @UnitPrice
END;
GO

EXEC p_z3 @UnitPrice = 10;
GO

-- zadanie 4
/*Utwórz funkcję f_z4, która wyświetli nazwę produktu (ProductName) oraz cenę jednostkową 
(UnitPrice) z tabeli Products. Tym razem jednak funkcja powinna wyświetlić dane tylko tych 
produktów, których cena jednostkowa jest większa niż wartość parametru funkcji. Sprawdź 
działanie funkcji.*/
CREATE OR ALTER FUNCTION f_z4(@UnitPrice FLOAT)
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, p.UnitPrice
    FROM Products p
    WHERE p.UnitPrice > @UnitPrice
);
GO

SELECT * FROM f_z4(10);
GO

-- zadanie 5
/*Utwórz procedurę p_z5, która wyświetli ProductName, UnitPrice oraz CategoryID dla 
wszystkich produktów, które należą do kategorii o nazwie (CategoryName) podanej jako 
parametr procedury. Nazwy kategorii są unikalne i można je odnaleźć w tabeli Categories 
(kolumna CategoryName). 
Wykonaj procedurę.*/
CREATE OR ALTER PROCEDURE p_z5
(@CategoryName NVARCHAR(30))
AS
BEGIN
    SELECT p.ProductName, p.UnitPrice, p.CategoryID
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
    WHERE c.CategoryName=@CategoryName
END;
GO

EXEC p_z5 @CategoryName ='Seafood';
GO

-- sprawdzenie opcji dla kategori
SELECT c.CategoryName FROM Categories c

-- sprawdzenie typu danych w tabeli
EXEC sp_help 'Categories';
GO

-- zadanie 6
/*Utwórz funkcję f_z6, która wyświetli ProductName, UnitPrice oraz CategoryID dla wszystkich 
produktów, które należą do kategorii o nazwie (CategoryName) podanej jako parametr 
procedury. Nazwy kategorii są unikalne i można je odnaleźć w tabeli Categories (kolumna 
CategoryName). 
Sprawdź działanie funkcji. */
CREATE OR ALTER FUNCTION f_z6(@CategoryName NVARCHAR(30))
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, p.UnitPrice, p.CategoryID
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
    WHERE c.CategoryName=@CategoryName
);
GO

SELECT * FROM f_z6('Seafood');
GO

-- zadanie 7
/*Utwórz funkcję f_z7, która wyświetli ProductID, ProductName, CategoryID, UnitPrice 
wszystkich produktów o cenach zawierających się przedziale wyznaczonym przez parametry 
funkcji.*/
CREATE OR ALTER FUNCTION f_z7(
    @MinPrice MONEY,
    @MaxPrice MONEY
)
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, p.UnitPrice, p.CategoryID
    FROM Products p
    WHERE p.Unitprice < @MaxPrice AND p.Unitprice > @MinPrice
);
GO

SELECT * FROM f_z7(10,30);
GO

-- zadanie 8
/*Utwórz funkcję f_z8. Skopiuj tekst funkcji f_z7 i dodaj jeden więcej parametr – 
@CategoryName. Funkcja powinna wyświetlić wszystkie dane produktów o cenach 
zawierających się przedziale wyznaczonym przez pierwsze dwa parametry funkcji. Ponadto 
rezultat powinien być ograniczony tylko do produktów z kategorii, której nazwa podana jest 
jako trzeci parametr funkcji.*/
CREATE OR ALTER FUNCTION f_z8(
    @MinPrice MONEY,
    @MaxPrice MONEY,
    @CategoryName NVARCHAR(30)
)
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, p.UnitPrice, p.CategoryID
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
    WHERE p.Unitprice < @MaxPrice AND p.Unitprice > @MinPrice AND c.CategoryName=@CategoryName
);
GO

SELECT * FROM f_z8(10,30,'Seafood');
GO

-- zadanie 9
/*Utwórz funkcję f_z9. Skopiuj tekst funkcji f_z8. Zmień funkcję f_z9 tak, żeby sprawdzała czy 
parametr @CategoryName jest równy NULL. Jeśli jest, to funkcja powinna wyświetlić dane 
produktów wszystkich kategorii.*/
CREATE OR ALTER FUNCTION f_z9(
    @MinPrice MONEY,
    @MaxPrice MONEY,
    @CategoryName NVARCHAR(30) = NULL
)
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, p.UnitPrice, p.CategoryID
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
    WHERE p.Unitprice < @MaxPrice AND p.Unitprice > @MinPrice AND (c.CategoryName=@CategoryName OR @CategoryName IS NULL)
);
GO

SELECT * FROM f_z9(10,30,'Seafood');
GO

SELECT * FROM f_z9(10,30,NULL);
GO

SELECT * FROM f_z9(10,30,DEFAULT);
GO

-- zadanie 10
/*Utwórz funkcję f_z10, która wyświetli Numer zamówienia i Datę zamówienia (OrderId, 
OrderDate) trzech najnowszych zamówień (Orders, WITH TIES) trzech najlepszych klientów 
(WITH TIES). Najlepszy klient to taki klient, który wydał najwięcej pieniędzy (na wszystkich 
zamówieniach). Wzór obliczenia kwoty za jedną linię zamówienia w tabeli [Order Details] to 
ROUND(Quantity*UnitPrice*CAST((1-Discount) AS MONEY),2).*/
CREATE OR ALTER FUNCTION f_z10()
RETURNS TABLE
AS
RETURN
(
    --TOP 3 klienci (WITH TIES)
    WITH BestCustomers AS (
        SELECT TOP 3 WITH TIES
            o.CustomerID,
            SUM(
                ROUND(od.Quantity * od.UnitPrice * CAST((1 - od.Discount) AS MONEY), 2)
            ) AS TotalSpent
        FROM [Orders] o
        JOIN [Order Details] od ON o.OrderID = od.OrderID
        GROUP BY o.CustomerID
        ORDER BY TotalSpent DESC
    )

    --TOP 3 najnowsze zamówienia (WITH TIES)
    SELECT ca.OrderID,
           ca.OrderDate
    FROM BestCustomers bc
    CROSS APPLY (
        SELECT TOP 3 WITH TIES
            o.OrderID,
            o.OrderDate
        FROM [Orders] o
        WHERE o.CustomerID = bc.CustomerID
        ORDER BY o.OrderDate DESC
    ) ca
);
GO

SELECT * FROM f_z10();
GO