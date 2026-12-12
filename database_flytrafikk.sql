-- Innsending eksamen database Flytrafikk

-- Slett gammel database og opprett på nytt
DROP DATABASE IF EXISTS Flytrafikk;
CREATE DATABASE Flytrafikk
CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; -- åpner for og skrive norsk i databasen

USE Flytrafikk;

-- A: Opprett tabeller

-- Land er 3NF
CREATE TABLE Land (
    LandID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Landskode CHAR(2) NOT NULL UNIQUE, -- Kandidatnøkkel
    Landnavn VARCHAR(100) NOT NULL
);

-- Flyplass er 3NF
CREATE TABLE Flyplass (
    FlyplassID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Flyplasskode CHAR(4) NOT NULL UNIQUE, -- Kandidatnøkkel
    Navn VARCHAR(100) NOT NULL,
    ByNavn VARCHAR(100) NOT NULL,
    LandID INT NOT NULL, -- Fremmednøkkel
    FOREIGN KEY (LandID) REFERENCES Land(LandID)
);

-- Flyselskap er 3NF
CREATE TABLE Flyselskap (
    FlyselskapID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Selskapskode CHAR(2) NOT NULL UNIQUE, -- Kandidatnøkkel
    Navn VARCHAR(100) NOT NULL,
    LandID INT NOT NULL, -- Fremmednøkkel
    FOREIGN KEY (LandID) REFERENCES Land(LandID)
);

-- Flyrute er 3NF
CREATE TABLE Flyrute (
    FlyruteID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Rutekode VARCHAR(100) NOT NULL UNIQUE, -- Kandidatnøkkel
    AvgangFlyplassID INT NOT NULL, -- Fremmednøkkel
    AnkomstFlyplassID INT NOT NULL, -- Fremmednøkkel
    FlyselskapID INT NOT NULL, -- Fremmednøkkel
    FOREIGN KEY (AvgangFlyplassID) REFERENCES Flyplass(FlyplassID),
    FOREIGN KEY (AnkomstFlyplassID) REFERENCES Flyplass(FlyplassID),
    FOREIGN KEY (FlyselskapID) REFERENCES Flyselskap(FlyselskapID),
    CHECK (AvgangFlyplassID <> AnkomstFlyplassID)
);

-- Produsent er 3NF
CREATE TABLE Produsent (
    ProdusentID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Produsentnavn VARCHAR(100) NOT NULL UNIQUE -- Kandidatnøkkel
);

-- Flytype er 3NF
CREATE TABLE Flytype (
    FlytypeID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Flytype VARCHAR(100) NOT NULL UNIQUE, -- Kandidatnøkkel
    ProdusentID INT NOT NULL, -- Fremmednøkkel
    FOREIGN KEY (ProdusentID) REFERENCES Produsent(ProdusentID)
);

-- Fly er 3NF
CREATE TABLE Fly (
    FlyID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Registreringsnummer VARCHAR(10) NOT NULL UNIQUE, -- Kandidatnøkkel
    FlytypeID INT NOT NULL, -- Fremmednøkkel
    Produksjonsaar SMALLINT NOT NULL,
    FOREIGN KEY (FlytypeID) REFERENCES Flytype(FlytypeID)
);

-- Person er 3NF
CREATE TABLE Person (
    PersonID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    Navn VARCHAR(100) NOT NULL,
    Stilling ENUM('Pilot','Andrepilot','Kabinpersonale') NOT NULL,
    Ansattnummer VARCHAR(10) NOT NULL UNIQUE  -- Kandidatnøkkel
);

-- Besetning er 3NF
CREATE TABLE Besetning (
    BesetningID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    PilotID INT NOT NULL, -- Fremmednøkkel
    AndrePilotID INT NOT NULL, -- Fremmednøkkel
    KabinpersonaleID INT NOT NULL, -- Fremmednøkkel
    FOREIGN KEY (PilotID) REFERENCES Person(PersonID),
    FOREIGN KEY (AndrePilotID) REFERENCES Person(PersonID),
    FOREIGN KEY (KabinpersonaleID) REFERENCES Person(PersonID),
    CHECK (
        PilotID <> AndrePilotID
        AND PilotID <> KabinpersonaleID
        AND AndrePilotID <> KabinpersonaleID
    )
);

-- Flyvning er 3NF
CREATE TABLE Flyvning (
    FlyvningID INT PRIMARY KEY AUTO_INCREMENT, -- Primærnøkkel
    FlyruteID INT NOT NULL, -- Fremmednøkkel
    Dato DATE NOT NULL,
    Avgangstid TIME NOT NULL,
    Ankomsttid TIME NOT NULL,
    FlyID INT NOT NULL, -- Fremmednøkkel
    BesetningID INT NOT NULL, -- Fremmednøkkel
    FOREIGN KEY (FlyruteID) REFERENCES Flyrute(FlyruteID),
    FOREIGN KEY (FlyID) REFERENCES Fly(FlyID),
    FOREIGN KEY (BesetningID) REFERENCES Besetning(BesetningID)
);


-- B: Eksempeldata

-- Land
INSERT INTO Land VALUES
(1,'NO','Norge'),
(2,'DK','Danmark'),
(3,'SE','Sverige'),
(4,'DE','Tyskland');

-- Flyplass
INSERT INTO Flyplass VALUES
(1,'TOS','Tromsø lufthavn','Tromsø',1),
(2,'EVE','Harstad/Narvik lufthavn','Evenes',1),
(3,'OSL','Oslo lufthavn','Gardermoen',1),
(4,'CPH','København lufthavn','København',2),
(5,'ARN','Stockholm lufthavn','Stockholm',3),
(6,'FRA','Frankfurt lufthavn','Frankfurt',4),
(7,'BGO','Bergen lufthavn','Bergen',1);

-- Flyselskap
INSERT INTO Flyselskap VALUES
(1,'DY','Norwegian Air Shuttle',1),
(2,'SK','SAS',2),
(3,'LH','Lufthansa',4),
(4,'WF','Widerøe',1);

-- Flyrute
INSERT INTO Flyrute VALUES
(1,'DY101',1,2,1),
(2,'DY102',2,3,1),
(3,'SK201',2,4,2),
(4,'SK202',3,5,2),
(5,'LH301',4,6,3),
(6,'WF401',7,2,4),
(7,'DY103',3,1,1),
(8,'SK203',4,3,2);

-- Produsent
INSERT INTO Produsent VALUES
(1,'Boeing'),
(2,'Airbus'),
(3,'De Havilland');

-- Flytype
INSERT INTO Flytype (FlytypeID, Flytype, ProdusentID) VALUES
(1,'Boeing 737-800',1),
(2,'Boeing 737 MAX 8',1),
(3,'Airbus A320',2),
(4,'Airbus A320neo',2),
(5,'Dash 8 Q400',3);

-- Fly
INSERT INTO Fly (
    FlyID,
    Registreringsnummer,
    FlytypeID,
    Produksjonsaar
) VALUES
(1,'LN-AAA',1,2015),
(2,'LN-BBB',2,2021),
(3,'SE-CCC',3,2018),
(4,'D-DDDD',4,2022),
(5,'LN-EEE',5,2014),
(6,'LN-FFF',1,2016);

-- Person
INSERT INTO Person VALUES
(1,'Morten Berg','Pilot','123456'),
(2,'Jon Hansen','Andrepilot','123457'),
(3,'Sara Nilsen','Kabinpersonale','123458'),
(4,'Morten Berg','Pilot','123459'),
(5,'Christtian Fjell','Andrepilot','213456'),
(6,'Ida Nilsen','Kabinpersonale','312456'),
(7,'Peter Flyger','Pilot','432156'),
(8,'Lars Fisker','Andrepilot','543216'),
(9,'Oda Evenes','Kabinpersonale','654321'),
(10,'Mats Båt','Pilot','987654'),
(11,'Petter Vind','Andrepilot','876543'),
(12,'Amalie Olsen','Kabinpersonale','765432');

-- Besetning
INSERT INTO Besetning VALUES
(1,1,2,3),
(2,4,5,6),
(3,7,8,9),
(4,10,11,12);

-- Flyvning
INSERT INTO Flyvning VALUES
(1,1,'2026-11-06','08:00','08:40',1,1),
(2,2,'2026-11-06','10:00','11:40',1,1),
(3,3,'2026-11-06','12:30','14:15',3,2),
(4,4,'2026-11-06','15:00','16:00',3,2),
(5,5,'2026-11-08','09:15','10:20',4,3),
(6,6,'2026-11-08','07:00','08:25',5,4),
(7,7,'2026-11-08','11:00','12:55',2,1),
(8,8,'2026-11-10','17:00','18:15',3,2),
(9,1,'2026-11-10','08:00','08:40',6,1),
(10,3,'2026-11-11','13:00','14:45',3,2),
(11,6,'2026-11-11','07:30','08:55',5,4),
(12,2,'2026-11-12','10:00','11:40',2,1),
(13,4,'2026-11-12','15:00','16:00',3,3),
(14,5,'2026-11-14','09:15','10:20',4,3),
(15,7,'2026-11-14','11:00','12:55',6,1);










-- C: 
-- 1 Inner JOIN: henter flyvninger via rute, flyplasser og flyselskap
SELECT v.FlyvningID, v.Dato, r.Rutekode, a.Flyplasskode AS Fra, b.Flyplasskode AS Til, s.Navn AS Flyselskap
FROM Flyvning v
INNER JOIN Flyrute r ON v.FlyruteID = r.FlyruteID
INNER JOIN Flyplass a ON r.AvgangFlyplassID = a.FlyplassID
INNER JOIN Flyplass b ON r.AnkomstFlyplassID = b.FlyplassID
INNER JOIN Flyselskap s ON r.FlyselskapID = s.FlyselskapID
ORDER BY v.Dato, v.Avgangstid;






-- 2 LEFT JOIN: Viser hvor mange flyvinger et flyselskap har 
SELECT s.Navn, COUNT(v.FlyvningID) AS AntallFlyvninger
FROM Flyselskap s
LEFT JOIN Flyrute r ON s.FlyselskapID = r.FlyselskapID
LEFT JOIN Flyvning v ON r.FlyruteID = v.FlyruteID
GROUP BY s.FlyselskapID, s.Navn
ORDER BY AntallFlyvninger DESC;





-- 3 GROUP BY og HAVING: viser antall flyruter som har 2 eller færre flyvninger.
SELECT r.Rutekode, 
COUNT(*) AS AntallFlyvninger
FROM Flyrute r
INNER JOIN Flyvning v ON r.FlyruteID = v.FlyruteID
GROUP BY r.FlyruteID, r.Rutekode
HAVING COUNT(*) <= 4
ORDER BY AntallFlyvninger DESC, r.Rutekode;




-- 4 Flere JOIN: hennter Flygning med Tilhørende besetning,
SELECT v.FlyvningID, r.Rutekode, p.Navn AS Pilot, ap.Navn AS Andrepilot, k.Navn AS Kabinpersonale
FROM Flyvning v
JOIN Flyrute r ON v.FlyruteID = r.FlyruteID
JOIN Besetning b ON v.BesetningID = b.BesetningID
JOIN Person p ON b.PilotID = p.PersonID
JOIN Person ap ON b.AndrePilotID = ap.PersonID
JOIN Person k ON b.KabinpersonaleID = k.PersonID
ORDER BY v.FlyvningID;




-- 5 RIGHT JOIN: viser antall flyplasser per land.
SELECT Landnavn, COUNT(FlyplassID) AS AntallFlyplasser
FROM Flyplass fp RIGHT JOIN Land l ON fp.LandID = l.LandID
GROUP BY l.LandID, l.Landnavn
ORDER BY AntallFlyplasser;




-- 6 WHERE: Viser alle flyvninger på en bestemt dato
SELECT r.Rutekode, a.Navn AS Avgangsflyplass, b.Navn AS Ankomstflyplass, v.Dato, v.Avgangstid, v.Ankomsttid
FROM Flyvning v
JOIN Flyrute r ON v.FlyruteID = r.FlyruteID
JOIN Flyplass a ON r.AvgangFlyplassID = a.FlyplassID
JOIN Flyplass b ON r.AnkomstFlyplassID = b.FlyplassID
WHERE v.Dato = '2026-11-10'
ORDER BY v.Avgangstid;



-- D: View: Viser flyvninger med dato, tider, ruter,
-- flyplasser, flyselskap og flyinformasjon.

CREATE OR REPLACE VIEW flyvningsoversikt AS
SELECT v.FlyvningID,
       v.Dato,
       v.Avgangstid,
       v.Ankomsttid,
       r.Rutekode,
       a.Flyplasskode AS Fra,
       b.Flyplasskode AS Til,
       s.Navn AS Flyselskap,
       f.Registreringsnummer,
       ft.Flytype,
       p.Produsentnavn AS Produsent
FROM Flyvning v
JOIN Flyrute r ON v.FlyruteID = r.FlyruteID
JOIN Flyplass a ON r.AvgangFlyplassID = a.FlyplassID
JOIN Flyplass b ON r.AnkomstFlyplassID = b.FlyplassID
JOIN Flyselskap s ON r.FlyselskapID = s.FlyselskapID
JOIN Fly f ON v.FlyID = f.FlyID
JOIN Flytype ft ON f.FlytypeID = ft.FlytypeID
JOIN Produsent p ON ft.ProdusentID = p.ProdusentID;

-- Se view:
SELECT *
FROM flyvningsoversikt
ORDER BY Dato, Avgangstid;
