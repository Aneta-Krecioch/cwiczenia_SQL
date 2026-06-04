--zadanie 5

--załadowanie środowiska
USE Northwind;
GO

--zadanie 1
/* Utwórz funkcję f_z1_sales, która zwróci nazwę pracownika (EmployeeID, FirstName,
LastName), całkowitą liczbę zamówionych produktów (Quantity) oraz sumę zamówionej
wartości (TotalValue) dla pracowników, którzy obsługiwali zamówienia, w których
łączna wartość zamówienia (suma UnitPrice * Quantity) jest większa niż podana
wartość parametru MinTotalValue.*/

--zadanie 2
/*Utwórz funkcję f_z2_order, która wyświetli dane produktów (ProductName, UnitPrice,
Quantity) dla zamówienia o podanym identyfikatorze OrderID. Dodatkowo funkcja
powinna przyjmować parametr MinQuantity i tylko produkty, których Quantity jest
większa niż ta wartość, będą wyświetlane.*/