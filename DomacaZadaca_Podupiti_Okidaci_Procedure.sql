USE AdventureWorksOBP

-- ZADACI PRAZNICI (SPAJANJE) --

--Za sve račune izdane 01.08.2002. i plaćene American Expressom ispisati njihove ID-eve i brojeve
-- te ime i prezime i grad kupca, ime i prezime komercijaliste te broj i podatke o isteku kreditne kartice.
-- Rezultate sortirati prema prezimenu kupca.
SELECT
r.IDRacun AS IDRacun, 
r.BrojRacuna AS RacunBroj,
k.Ime AS ImeKupca,
k.Prezime AS PrezimeKupca,
g.Naziv AS NazivGrada,
kom.Ime AS ImeKomercijaliste,
kom.Prezime AS PrezimeKomercijaliste,
kk.Broj AS BrojKreditneKartice,
kk.IstekMjesec AS IstekMjesecKreditneKartice,
kk.IstekGodina AS IstekGodinaKreditneKartice

FROM Racun AS r

INNER JOIN Kupac AS k
ON k.IDKupac = r.KupacID
INNER JOIN Grad AS g
ON g.IDGrad = k.GradID
INNER JOIN Komercijalist AS Kom
ON kom.IDKomercijalist = r.KomercijalistID
INNER JOIN KreditnaKartica AS kk
ON kk.IDKreditnaKartica = r.KreditnaKarticaID

WHERE r.DatumIzdavanja = '20020801' AND kk.Tip = 'Visa'
ORDER BY PrezimeKupca


--Ispisati nazive proizvoda koji su na nekoj stavci računa prodani u više od 35 komada.
--Svaki proizvod navesti samo jednom.
SELECT DISTINCT
p.Naziv AS NazivProizvoda, Kolicina
FROM Stavka AS s
INNER JOIN Proizvod AS p
ON p.IDProizvod = s.ProizvodID
WHERE s.Kolicina > 35


-- AGREGATNE FUNKCIJE i GRUPIRANJE --
--------------------------------------------------------------------------------------------
--Ispišite sve boje proizvoda i pokraj svake napišite koliko proizvoda ima tu boju.
SELECT 
Boja, COUNT(*) AS BrojProizvoda
FROM Proizvod
GROUP BY Boja

--Promijenite prethodni upit tako da sortirate padajuće prema broju proizvoda.
SELECT 
Boja, COUNT(*) AS BrojProizvoda
FROM Proizvod
GROUP BY Boja
ORDER BY BrojProizvoda DESC

--Promijenite prethodni upit tako da isključite nedefiniranu boju.
SELECT 
Boja, COUNT(*) AS BrojProizvoda
FROM Proizvod
WHERE Boja IS NOT NULL
GROUP BY Boja
ORDER BY BrojProizvoda DESC
--Ispišite koliko proizvoda svake boje ima u svakoj od potkategorija. Sortirajte prema potkategoriji i prema boji.
SELECT 
Boja, PotkategorijaID, COUNT(*) AS Kolicina
FROM Proizvod
GROUP BY Boja, PotkategorijaID
ORDER BY PotkategorijaID, Boja

--Promijenite prethodni upit tako da ispišete 10 kategorija i boja s najviše proizvoda.
SELECT TOP (10)
Boja, PotkategorijaID, COUNT(*) AS Kolicina
FROM Proizvod
WHERE Boja IS NOT NULL
GROUP BY Boja, PotkategorijaID
--HAVING COUNT(*) >14
ORDER BY Kolicina DESC

-------------------------------------------------------------------------------------
--Promijenite prethodni upit tako da umjesto ID potkategorije ispišete njen naziv.
SELECT TOP(10)
p.Boja, pk.Naziv AS NazivPotkategorije, COUNT(*) AS Kolicina
FROM Proizvod AS p
INNER JOIN Potkategorija AS pk
ON pk.IDPotkategorija = p.PotkategorijaID
WHERE p.Boja IS NOT NULL
GROUP BY p.Boja, pk.Naziv
ORDER BY Kolicina DESC

--Ispišite nazive svih kategorija i pokraj svake napišite koliko potkategorija je u njoj.
SELECT
kat.Naziv AS NazivKategorije, COUNT(pk.IDPotkategorija) AS BrojPotkategorija
FROM Kategorija AS kat
INNER JOIN Potkategorija AS pk
ON kat.IDKategorija = pk.KategorijaID
GROUP BY kat.Naziv

--Ispišite nazive svih kategorija i pokraj svake napišite koliko proizvoda je u njoj.
SELECT
kat.Naziv AS NazivKategorije, COUNT(*) AS BrojProizvoda
FROM Kategorija AS kat
INNER JOIN Potkategorija AS pk
ON kat.IDKategorija = pk.KategorijaID
INNER JOIN Proizvod AS p
ON pk.IDPotkategorija = p.PotkategorijaID
GROUP BY kat.Naziv

--Ispišite sve različite cijene proizvoda i napišite koliko proizvoda ima svaku cijenu.
SELECT DISTINCT
CijenaBezPDV AS Cijena, COUNT(CijenaBezPDV) AS KolicinaProizvoda
FROM Proizvod
GROUP BY CijenaBezPDV

--Ispišite koliko je računa izdano koje godine.
SELECT
YEAR(DatumIzdavanja) AS Godina, COUNT(*) AS BrojRacuna
FROM Racun
GROUP BY YEAR(DatumIzdavanja)
ORDER BY Godina

--Ispišite brojeve svih račune izdane kupcu 377 i pokraj svakog ispišite ukupnu cijenu po svim stavkama.
SELECT
r.BrojRacuna AS BrojRacuna, SUM(s.UkupnaCijena) AS UkupnaCijena
FROM Racun AS r
INNER JOIN Stavka AS s
ON r.IDRacun = s.RacunID
INNER JOIN Proizvod AS p
ON p.IDProizvod = s.ProizvodID
--INNER JOIN Kupac AS k
--ON k.IDKupac = r.KupacID
WHERE r.KupacID = 377
GROUP BY r.BrojRacuna

--Ispišite ukupno zarađene iznose i broj prodanih primjeraka za svaki od ikad prodanih proizvoda.
SELECT
p.Naziv AS NazivProizvoda,
		SUM(s.UkupnaCijena) AS UkupnaZarada,
		SUM(s.Kolicina) AS UkupnoProdano
FROM Proizvod AS p
INNER JOIN Stavka AS s
ON s.ProizvodID = p.IDProizvod
GROUP BY p.Naziv
ORDER BY UkupnoProdano

--Ispišite ukupno zarađene iznose za svaki od proizvoda koji je prodan u više od 2000 primjeraka.
SELECT
p.Naziv AS NazivProizvoda, SUM(s.UkupnaCijena) AS UkupnaZarada, SUM(s.Kolicina) AS BrojProdanihPrimjeraka
FROM Proizvod AS p
INNER JOIN Stavka AS s
ON s.ProizvodID = p.IDProizvod
GROUP BY p.Naziv
HAVING SUM(s.Kolicina) > 2000
ORDER BY BrojProdanihPrimjeraka DESC

--Ispišite ukupno zarađene iznose za svaki od proizvoda koji je prodan u više od 2.000 primjeraka ili
-- je zaradio više od 2.000.000 dolara.
SELECT
p.Naziv AS NazivProizvoda, SUM(s.UkupnaCijena) AS UkupnaZarada, SUM(s.Kolicina) AS BrojProdanihPrimjeraka
FROM Proizvod AS p
INNER JOIN Stavka AS s
ON s.ProizvodID = p.IDProizvod
GROUP BY p.Naziv
HAVING SUM(s.Kolicina) > 2000 OR SUM(s.UkupnaCijena) > 2000000
ORDER BY BrojProdanihPrimjeraka DESC



-- ZADACI PODUPITI --

--Vratite sve proizvode čija je cijena pet ili više puta veća od prosjeka.
SELECT *
FROM Proizvod
WHERE CijenaBezPDV >= 5 * (SELECT AVG(CijenaBezPDV) AS ProsječnaCijena
FROM Proizvod
)

--Vratite sve proizvode koji su prodavani, ali u količini manjoj od 5.
SELECT *
FROM Proizvod
WHERE IDProizvod IN (
    SELECT ProizvodID
    FROM Stavka
    GROUP BY ProizvodID
    HAVING SUM(Kolicina) < 5
)

--Vratite sve proizvode koji nikad nisu prodani:
	--Pomoću IN ili NOT IN
SELECT *
FROM Proizvod
WHERE IDProizvod NOT IN (
    SELECT ProizvodID
    FROM Stavka
)

	--Pomoću EXISTS ili NOT EXISTS
SELECT *
FROM Proizvod AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM Stavka AS s
    WHERE s.ProizvodID = p.IDProizvod
)

	--Pomoću spajanja
SELECT *
FROM Proizvod AS p
LEFT JOIN Stavka AS s
ON p.IDProizvod = s.ProizvodID
WHERE s.ProizvodID IS NULL

--Vratite količinu zarađenog novca za svaku boju proizvoda.
SELECT Boja,
       (SELECT SUM(s.Kolicina * pr.CijenaBezPDV)
        FROM Stavka AS s
        INNER JOIN Proizvod AS pr
		ON s.ProizvodID = pr.IDProizvod
        WHERE pr.Boja = p.Boja) AS Zarada
FROM Proizvod p
GROUP BY Boja

--Vratite količinu zarađenog novca za svaku boju proizvoda, ali samo za one boje koje su zaradile više od 20.000.000.
SELECT Boja,
       (SELECT SUM(s.Kolicina * pr.CijenaBezPDV)
        FROM Stavka AS s
        INNER JOIN Proizvod AS pr
		ON s.ProizvodID = pr.IDProizvod
        WHERE pr.Boja = p.Boja) AS Zarada
FROM Proizvod AS p
GROUP BY Boja
HAVING (SELECT SUM(s.Kolicina * pr.CijenaBezPDV)
        FROM Stavka AS s
        INNER JOIN Proizvod AS pr
		ON s.ProizvodID = pr.IDProizvod
        WHERE pr.Boja = p.Boja) > 20000000


--Vratiti sve proizvode koji imaju dodijeljenu potkategoriju i koji su prodani u količini većoj od 5000.
--Uz svaki proizvod vratiti prodanu količinu i naziv kategorije.

SELECT p.Naziv AS NazivProizvoda,
       kat.Naziv AS NazivKategorije,
       (SELECT SUM(s.Kolicina)
        FROM Stavka AS s
        WHERE s.ProizvodID = p.IDProizvod) AS ProdanaKolicina
FROM Proizvod AS p
INNER JOIN Potkategorija AS pk
    ON p.PotkategorijaID = pk.IDPotkategorija
INNER JOIN Kategorija AS kat
    ON pk.KategorijaID = kat.IDKategorija
WHERE (SELECT SUM(s.Kolicina)
       FROM Stavka AS s
       WHERE s.ProizvodID = p.IDProizvod) > 5000



-- ZADACI OKIDAČI --

--Promijenite okidač tako da upisuje staru i novu vrijednost promijenjenog prezimena u Zapisnik.
GO
DROP TRIGGER trg_AfterUpdate_Polaznik
GO
CREATE TRIGGER trg_AfterUpdate_Polaznik
ON Polaznik
AFTER UPDATE
AS
BEGIN
    INSERT INTO Zapisnik (Akcija, Detalji)
    SELECT 'UPDATE', 'Prezime ' + d.Prezime + ' promijenjeno u ' + i.Prezime
    FROM deleted AS d
    INNER JOIN inserted AS i
    ON d.IDPolaznik = i.IDPolaznik
    WHERE d.Prezime <> i.Prezime
END
INSERT INTO Polaznik (Ime, Prezime) VALUES ('Unos', 'Peti')
UPDATE Polaznik SET Prezime = 'Novo prezime'



-- ZADACI PROCEDURE --

/*4.Napišite proceduru koja prima dvije cijene i vraća nazive i cijene svih proizvoda čija cijena
je u zadanom rasponu. Pozovite proceduru na oba načina. Uklonite proceduru.*/
GO
CREATE PROCEDURE CijeneIProizvodi
    @PrvaCijena DECIMAL(10,2),
    @DrugaCijena DECIMAL(10,2)
AS
BEGIN
    SELECT Naziv, CijenaBezPDV
    FROM Proizvod
    WHERE CijenaBezPDV BETWEEN @PrvaCijena AND @DrugaCijena
ORDER BY CijenaBezPDV DESC
END

GO
--Pozivanje procedure na oba načina:
--Bitan redoslijed
EXEC CijeneIProizvodi 200, 1000;

EXEC CijeneIProizvodi
    @PrvaCijena = 200,
    @DrugaCijena = 1000;

--Uklonite proceduru
DROP PROCEDURE CijeneIProizvodi
GO


/*5.Napišite proceduru koja prima četiri parametra potrebna za unos nove kreditne kartice.
Neka procedura napravi novi zapis u KreditnaKartica. Neka procedura prije i nakon umetanja dohvati
broj zapisa u tablici. Pozovite proceduru na oba načina. Uklonite proceduru.*/

GO
CREATE PROCEDURE UnosNoveKreditneKartice
    @Broj nvarchar(30),
    @Tip nvarchar(30),
    @IstekMjesec nvarchar(20),
    @IstekGodina nvarchar(20)
AS
BEGIN
    DECLARE @PrijeUmetanja int;
    DECLARE @PoslijeUmetanja int;

    SELECT @PrijeUmetanja = COUNT(*) FROM KreditnaKartica;

    INSERT INTO KreditnaKartica (Tip, Broj, IstekMjesec, IstekGodina)
    VALUES (@Tip, @Broj, @IstekMjesec, @IstekGodina);

    SELECT @PoslijeUmetanja = COUNT(*) FROM KreditnaKartica;

    SELECT @PrijeUmetanja AS BrojZapisaPrijeUmetanja,
           @PoslijeUmetanja AS BrojZapisaPoslijeUmetanja;
END
GO
--Pozovite proceduru
--Bitan redoslijed
EXEC UnosNoveKreditneKartice
    'Visa',
    '1111222233334444',
    '12',
    '2030'
--nije bitan redoslijed upisivanja parametara
EXEC UnosNoveKreditneKartice
    @Tip = 'Visa',
    @Broj = '1111222233334444',
    @IstekMjesec = '12',
    @IstekGodina = '2030'

--Uklonite proceduru
DROP PROCEDURE UnosNoveKreditneKartice
GO


/*8.Napišite proceduru koja prima kriterij po kojemu ćete filtrirati prezimena iz tablice Kupac.
Neka procedura pomoću izlaznog parametra vrati broj zapisa koji zadovoljavaju zadani
kriterij. Neka procedura vrati i sve zapise koji zadovoljavaju kriterij. Pozovite proceduru i
ispišite vraćenu vrijednost. Uklonite proceduru.*/
GO
CREATE PROCEDURE FiltriranjeKupacaPoPrezimenu
    @Kriterij nvarchar(50),
    @BrojZapisa int OUTPUT
AS
BEGIN
    SELECT * FROM Kupac WHERE Prezime LIKE @Kriterij;
    SELECT @BrojZapisa = COUNT(*) FROM Kupac WHERE Prezime LIKE @Kriterij;
END
GO
--Pozovite proceduru i ispišite vraćenu vrijednost
DECLARE @Ukupno int;

EXEC FiltriranjeKupacaPoPrezimenu
    @Kriterij = 'A%',
    @BrojZapisa = @Ukupno OUTPUT;

PRINT 'Broj zapisa koji zadovoljavaju kriterij: ' + CAST(@Ukupno AS nvarchar(20));

--Uklonite proceduru
DROP PROCEDURE FiltriranjeKupacaPoPrezimenu
GO


/*9.Napišite proceduru koja za zadanog komercijalistu pomoću izlaznih parametara vraća
njegovo ime i prezime te ukupnu količinu izdanih računa.*/
GO
CREATE PROCEDURE PregledKomercijalista
    @IDKomercijalist int,
    @Ime nvarchar(50) OUTPUT,
    @Prezime nvarchar(50) OUTPUT,
    @UkupnoRacuna int OUTPUT
AS
BEGIN

    SELECT
    @Ime = Ime,
    @Prezime = Prezime
    FROM Komercijalist WHERE IDKomercijalist = @IDKomercijalist

    SELECT @UkupnoRacuna = COUNT(BrojRacuna) FROM Racun WHERE KomercijalistID = @IDKomercijalist;
END

--Pozovite proceduru
DECLARE
    @Ime nvarchar(50),
    @Prezime nvarchar(50),
    @UkupnoRacuna int;

EXEC PregledKomercijalista
    @IDKomercijalist = 275,
    @Ime = @Ime OUTPUT,
    @Prezime = @Prezime OUTPUT,
    @UkupnoRacuna = @UkupnoRacuna OUTPUT;

PRINT 'Ime: ' + @Ime;
PRINT 'Prezime: ' + @Prezime;
PRINT 'Ukupan broj izdanih računa: ' + CAST(@UkupnoRacuna AS nvarchar(10));

--Uklonite proceduru
DROP PROCEDURE PregledKomercijalista
GO


