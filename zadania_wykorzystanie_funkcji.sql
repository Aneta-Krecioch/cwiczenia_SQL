--zadanie 5

--załadowanie środowiska
USE Northwind;
GO

--zadanie 1
/*Utwórz funkcję f_z1_sales, która zwróci nazwę pracownika
(EmployeeID, FirstName,LastName),
całkowitą liczbę zamówionych produktów (Quantity) oraz sumę zamówionej
wartości (TotalValue) dla pracowników, którzy obsługiwali zamówienia, w których
łączna wartość zamówienia (suma UnitPrice * Quantity) jest większa niż podana
wartość parametru MinTotalValue.*/

--definicja funkcji
CREATE OR ALTER FUNCTION f_z1_sales(@MinTotalValue MONEY)
RETURNS TABLE
AS
RETURN (
    SELECT 
        e.EmployeeID
        ,e.FirstName
        ,e.LastName
        ,SUM(od.Quantity) AS Quantity
        ,SUM(od.UnitPrice*od.Quantity) AS TotalValue
    FROM [Employees] e
    JOIN [Orders] o ON o.EmployeeID = e.EmployeeID
    JOIN [Order Details] od ON od.OrderID   = o.OrderID
    GROUP BY
        e.EmployeeID
        ,e.FirstName
        ,e.LastName
    HAVING
        SUM(od.UnitPrice*od.Quantity) > @MinTotalValue
);
GO

--sprawdzenie działania funkcji
SELECT * FROM f_z1_sales(50000);
GO

--zadanie 2
/*Utwórz funkcję f_z2_order, która wyświetli dane produktów (ProductName, UnitPrice,
Quantity) dla zamówienia o podanym identyfikatorze OrderID. Dodatkowo funkcja
powinna przyjmować parametr MinQuantity i tylko produkty, których Quantity jest
większa niż ta wartość, będą wyświetlane.*/

--weryfikacja informacji o tabelach
EXEC sp_help 'Products';
GO
--ProductName (łączenie ProductID)

EXEC sp_help 'Order Details';
GO
--Quantity smallint
--OrderID int

--definicja funkcji 
CREATE OR ALTER FUNCTION f_z2_order(
    @OrderID INT,
    @MinQuantity INT 
)
RETURNS TABLE
AS
RETURN(
    SELECT p.ProductName, od.UnitPrice, od.Quantity
    FROM [Order Details] od
    JOIN [Products] p ON p.ProductID = od.ProductID
    WHERE od.OrderID=@OrderID AND od.Quantity > @MinQuantity
);
GO

--sprawdzenie dostępnych ID w danych
SELECT od.OrderID FROM [Order Details] od;
GO
--pryzkłady OrderID
--10317
--10370

--przykładowe wywołania funkcji
SELECT * FROM f_z2_order(10317, 1);
GO

SELECT * FROM f_z2_order(10370, 5);
GO