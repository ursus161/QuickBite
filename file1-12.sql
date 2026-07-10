
DROP TABLE Plangeri CASCADE CONSTRAINTS;
DROP TABLE Recenzii CASCADE CONSTRAINTS;
DROP TABLE Utilizari_Promotii CASCADE CONSTRAINTS;
DROP TABLE Promotii CASCADE CONSTRAINTS;
DROP TABLE Preluare_Comanda CASCADE CONSTRAINTS;
DROP TABLE Vehicule CASCADE CONSTRAINTS;
DROP TABLE Curieri CASCADE CONSTRAINTS;
DROP TABLE Detalii_Comanda CASCADE CONSTRAINTS;
DROP TABLE Produse CASCADE CONSTRAINTS;
DROP TABLE Comenzi CASCADE CONSTRAINTS;
DROP TABLE Adrese_Clienti CASCADE CONSTRAINTS;
DROP TABLE Restaurante CASCADE CONSTRAINTS;
DROP TABLE Clienti CASCADE CONSTRAINTS;

DROP SEQUENCE seq_clienti;
DROP SEQUENCE seq_adrese;
DROP SEQUENCE seq_restaurante;
DROP SEQUENCE seq_produse;
DROP SEQUENCE seq_comenzi;
DROP SEQUENCE seq_curieri;
DROP SEQUENCE seq_vehicule;
DROP SEQUENCE seq_preluare;
DROP SEQUENCE seq_promotii;
DROP SEQUENCE seq_utilizari;
DROP SEQUENCE seq_recenzii;
DROP SEQUENCE seq_plangeri;
 
CREATE SEQUENCE seq_clienti START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_adrese START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_restaurante START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_produse START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_comenzi START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_curieri START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_vehicule START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_preluare START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_promotii START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_utilizari START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_recenzii START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_plangeri START WITH 1 INCREMENT BY 1;

 
CREATE TABLE Clienti (
    id_client NUMBER PRIMARY KEY,
    nume VARCHAR2(100) NOT NULL,
    prenume VARCHAR2(100) NOT NULL,
    telefon VARCHAR2(15) NOT NULL UNIQUE,
    email VARCHAR2(150) NOT NULL UNIQUE,
    data_inregistrare DATE DEFAULT SYSDATE NOT NULL
);

CREATE TABLE Adrese_Clienti (
    id_adresa NUMBER PRIMARY KEY,
    id_client NUMBER NOT NULL,
    strada VARCHAR2(200) NOT NULL,
    numar VARCHAR2(10) NOT NULL,
    bloc VARCHAR2(10),
    apartament VARCHAR2(10),
    oras VARCHAR2(100) NOT NULL,
    cod_postal VARCHAR2(10) NOT NULL,
    CONSTRAINT fk_adrese_client FOREIGN KEY (id_client) REFERENCES Clienti(id_client) ON DELETE CASCADE
);

CREATE TABLE Restaurante (
    id_restaurant NUMBER PRIMARY KEY,
    nume VARCHAR2(200) NOT NULL,
    adresa VARCHAR2(300) NOT NULL,
    telefon VARCHAR2(15) NOT NULL UNIQUE,
    rating_mediu NUMBER(2,1) DEFAULT 0,
    categorie VARCHAR2(100) NOT NULL,
    CONSTRAINT chk_rating_restaurant CHECK (rating_mediu BETWEEN 0 AND 5)
);

CREATE TABLE Produse (
    id_produs NUMBER PRIMARY KEY,
    id_restaurant NUMBER NOT NULL,
    nume VARCHAR2(200) NOT NULL,
    pret NUMBER(10,2) NOT NULL,
    descriere VARCHAR2(500),
    disponibil CHAR(1) DEFAULT 'D',
    CONSTRAINT fk_produse_restaurant FOREIGN KEY (id_restaurant) REFERENCES Restaurante(id_restaurant) ON DELETE CASCADE,
    CONSTRAINT chk_pret CHECK (pret > 0),
    CONSTRAINT chk_disponibil CHECK (disponibil IN ('D', 'I'))
);

CREATE TABLE Comenzi (
    id_comanda NUMBER PRIMARY KEY,
    id_client NUMBER NOT NULL,
    id_restaurant NUMBER NOT NULL,
    id_adresa NUMBER NOT NULL,
    data_comanda DATE DEFAULT SYSDATE NOT NULL,
    valoare_totala NUMBER(10,2) NOT NULL,
    metoda_plata VARCHAR2(50) NOT NULL,
    status VARCHAR2(50) DEFAULT 'plasata',
    CONSTRAINT fk_comenzi_client FOREIGN KEY (id_client) REFERENCES Clienti(id_client) ON DELETE CASCADE,
    CONSTRAINT fk_comenzi_restaurant FOREIGN KEY (id_restaurant) REFERENCES Restaurante(id_restaurant) ON DELETE CASCADE,
    CONSTRAINT fk_comenzi_adresa FOREIGN KEY (id_adresa) REFERENCES Adrese_Clienti(id_adresa) ON DELETE CASCADE,
    CONSTRAINT chk_valoare CHECK (valoare_totala >= 0),
    CONSTRAINT chk_metoda CHECK (metoda_plata IN ('card', 'cash', 'online')),
    CONSTRAINT chk_status CHECK (status IN ('plasata', 'in_preparare', 'in_livrare', 'livrata', 'anulata'))
);

CREATE TABLE Detalii_Comanda (
    id_comanda NUMBER NOT NULL,
    id_produs NUMBER NOT NULL,
    cantitate NUMBER NOT NULL,
    pret_unitar NUMBER(10,2) NOT NULL,
    subtotal NUMBER(10,2) NOT NULL,
    CONSTRAINT pk_detalii PRIMARY KEY (id_comanda, id_produs),
    CONSTRAINT fk_det_comanda FOREIGN KEY (id_comanda) REFERENCES Comenzi(id_comanda) ON DELETE CASCADE,
    CONSTRAINT fk_det_produs FOREIGN KEY (id_produs) REFERENCES Produse(id_produs) ON DELETE CASCADE,
    CONSTRAINT chk_cantitate CHECK (cantitate > 0),
    CONSTRAINT chk_pret_unit CHECK (pret_unitar > 0),
    CONSTRAINT chk_subtotal CHECK (subtotal >= 0)
);

CREATE TABLE Curieri (
    id_curier NUMBER PRIMARY KEY,
    nume VARCHAR2(100) NOT NULL,
    prenume VARCHAR2(100) NOT NULL,
    telefon VARCHAR2(15) NOT NULL UNIQUE,
    rating_mediu NUMBER(2,1) DEFAULT 0,
    disponibil CHAR(1) DEFAULT 'D',
    CONSTRAINT chk_rating_curier CHECK (rating_mediu BETWEEN 0 AND 5),
    CONSTRAINT chk_disp_curier CHECK (disponibil IN ('D', 'I'))
);

CREATE TABLE Vehicule (
    id_vehicul NUMBER PRIMARY KEY,
    numar_inmatriculare VARCHAR2(20) NOT NULL UNIQUE,
    tip VARCHAR2(50) NOT NULL,
    capacitate_livrari NUMBER DEFAULT 5,
    CONSTRAINT chk_tip CHECK (tip IN ('bicicleta', 'scuter', 'masina')),
    CONSTRAINT chk_capacitate CHECK (capacitate_livrari > 0)
);

CREATE TABLE Preluare_Comanda (
    id_preluare NUMBER PRIMARY KEY,
    id_curier NUMBER NOT NULL,
    id_vehicul NUMBER NOT NULL,
    id_comanda NUMBER NOT NULL UNIQUE,
    data_preluare DATE DEFAULT SYSDATE NOT NULL,
    data_livrare DATE,
    distanta_km NUMBER(5,2),
    CONSTRAINT fk_prel_curier FOREIGN KEY (id_curier) REFERENCES Curieri(id_curier) ON DELETE CASCADE,
    CONSTRAINT fk_prel_vehicul FOREIGN KEY (id_vehicul) REFERENCES Vehicule(id_vehicul) ON DELETE CASCADE,
    CONSTRAINT fk_prel_comanda FOREIGN KEY (id_comanda) REFERENCES Comenzi(id_comanda) ON DELETE CASCADE,
    CONSTRAINT chk_distanta CHECK (distanta_km >= 0)
);

CREATE TABLE Promotii (
    id_promotie NUMBER PRIMARY KEY,
    id_restaurant NUMBER NOT NULL,
    cod_promotie VARCHAR2(50) NOT NULL UNIQUE,
    descriere VARCHAR2(300),
    discount_procent NUMBER(5,2) NOT NULL,
    data_inceput DATE NOT NULL,
    data_sfarsit DATE NOT NULL,
    CONSTRAINT fk_prom_restaurant FOREIGN KEY (id_restaurant) REFERENCES Restaurante(id_restaurant) ON DELETE CASCADE,
    CONSTRAINT chk_discount CHECK (discount_procent BETWEEN 0 AND 100)
);

CREATE TABLE Utilizari_Promotii (
    id_utilizare NUMBER PRIMARY KEY,
    id_promotie NUMBER NOT NULL,
    id_comanda NUMBER NOT NULL UNIQUE,
    valoare_discount NUMBER(10,2) NOT NULL,
    data_utilizare DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT fk_util_promotie FOREIGN KEY (id_promotie) REFERENCES Promotii(id_promotie) ON DELETE CASCADE,
    CONSTRAINT fk_util_comanda FOREIGN KEY (id_comanda) REFERENCES Comenzi(id_comanda) ON DELETE CASCADE,
    CONSTRAINT chk_val_discount CHECK (valoare_discount >= 0)
);

CREATE TABLE Recenzii (
    id_recenzie NUMBER PRIMARY KEY,
    id_client NUMBER NOT NULL,
    id_comanda NUMBER NOT NULL UNIQUE,
    id_restaurant NUMBER NOT NULL,
    rating NUMBER(1) NOT NULL,
    comentariu VARCHAR2(1000),
    data_recenzie DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT fk_rec_client FOREIGN KEY (id_client) REFERENCES Clienti(id_client) ON DELETE CASCADE,
    CONSTRAINT fk_rec_comanda FOREIGN KEY (id_comanda) REFERENCES Comenzi(id_comanda) ON DELETE CASCADE,
    CONSTRAINT fk_rec_restaurant FOREIGN KEY (id_restaurant) REFERENCES Restaurante(id_restaurant) ON DELETE CASCADE,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5)
);

CREATE TABLE Plangeri (
    id_plangere NUMBER PRIMARY KEY,
    id_client NUMBER NOT NULL,
    id_comanda NUMBER NOT NULL,
    id_curier NUMBER,
    tip_plangere VARCHAR2(100) NOT NULL,
    descriere VARCHAR2(1000) NOT NULL,
    status VARCHAR2(50) DEFAULT 'deschisa',
    data_plangere DATE DEFAULT SYSDATE NOT NULL,
    data_rezolvare DATE,
    CONSTRAINT fk_pl_client FOREIGN KEY (id_client) REFERENCES Clienti(id_client) ON DELETE CASCADE,
    CONSTRAINT fk_pl_comanda FOREIGN KEY (id_comanda) REFERENCES Comenzi(id_comanda) ON DELETE CASCADE,
    CONSTRAINT fk_pl_curier FOREIGN KEY (id_curier) REFERENCES Curieri(id_curier) ON DELETE SET NULL,
    CONSTRAINT chk_tip_pl CHECK (tip_plangere IN ('intarziere', 'calitate_produs', 'comportament_curier', 'altele')),
    CONSTRAINT chk_status_pl CHECK (status IN ('deschisa', 'in_rezolvare', 'rezolvata', 'inchisa'))
);

DESC PLANGERI;
COMMIT; 

--pana aici am avut punctul 10 de crearea tabelelor, dupa o sa am insert urile necesare pctului 11

-- Clienti (15)
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Popescu', 'Ion', '0721123456', 'ion.popescu@gmail.com', TO_DATE('2024-01-15', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Ionescu', 'Maria', '0722234567', 'maria.ionescu@yahoo.com', TO_DATE('2024-01-20', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Popa', 'Andrei', '0723345678', 'andrei.popa@gmail.com', TO_DATE('2024-02-10', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Dumitru', 'Elena', '0724456789', 'elena.dumitru@outlook.com', TO_DATE('2024-02-15', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Georgescu', 'Mihai', '0725567890', 'mihai.georgescu@gmail.com', TO_DATE('2024-03-01', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Stanciu', 'Ana', '0726678901', 'ana.stanciu@yahoo.com', TO_DATE('2024-03-10', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Constantinescu', 'Vlad', '0727789012', 'vlad.const@gmail.com', TO_DATE('2024-03-20', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Marinescu', 'Ioana', '0728890123', 'ioana.marinescu@gmail.com', TO_DATE('2024-04-05', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Tudor', 'George', '0729901234', 'george.tudor@yahoo.com', TO_DATE('2024-04-12', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Vasilescu', 'Alexandra', '0730012345', 'alex.vasilescu@gmail.com', TO_DATE('2024-04-18', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Radu', 'Stefan', '0731123457', 'stefan.radu@outlook.com', TO_DATE('2024-04-25', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Munteanu', 'Diana', '0732234568', 'diana.munteanu@gmail.com', TO_DATE('2024-05-01', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Cristea', 'Bogdan', '0733345679', 'bogdan.cristea@yahoo.com', TO_DATE('2024-05-05', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Dobre', 'Raluca', '0734456780', 'raluca.dobre@gmail.com', TO_DATE('2024-05-10', 'YYYY-MM-DD'));
INSERT INTO Clienti VALUES (seq_clienti.NEXTVAL, 'Badea', 'Cristian', '0735567891', 'cristian.badea@yahoo.com', SYSDATE);

-- Adrese (18)
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 1, 'Calea Victoriei', '12', NULL, NULL, 'Bucuresti', '010071');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 1, 'Bd. Unirii', '45', 'A2', '15', 'Bucuresti', '030823');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 2, 'Str. Republicii', '23', NULL, NULL, 'Cluj-Napoca', '400015');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 3, 'Aleea Florilor', '7', 'B1', '8', 'Bucuresti', '021233');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 4, 'Str. Mihai Eminescu', '89', NULL, NULL, 'Iasi', '700020');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 5, 'Bd. Carol I', '34', 'C3', '22', 'Brasov', '500091');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 6, 'Str. Libertatii', '56', NULL, NULL, 'Timisoara', '300011');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 7, 'Calea Dorobantilor', '101', 'D4', '35', 'Bucuresti', '011233');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 8, 'Str. Aviatiei', '12', 'E1', '4', 'Bucuresti', '011465');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 9, 'Bd. Magheru', '28', NULL, NULL, 'Bucuresti', '010334');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 10, 'Str. Romana', '65', 'F2', '19', 'Bucuresti', '020125');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 11, 'Aleea Teilor', '14', NULL, NULL, 'Constanta', '900178');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 12, 'Str. Plopilor', '33', 'G5', '27', 'Bucuresti', '013685');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 13, 'Calea Mosilor', '78', NULL, NULL, 'Bucuresti', '020845');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 14, 'Bd. Basarabia', '120', 'H3', '11', 'Bucuresti', '021231');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 15, 'Str. Stefan cel Mare', '5', NULL, NULL, 'Suceava', '720003');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 3, 'Bd. Titulescu', '52', NULL, NULL, 'Bucuresti', '011141');
INSERT INTO Adrese_Clienti VALUES (seq_adrese.NEXTVAL, 10, 'Aleea Campului', '19', 'I2', '8', 'Bucuresti', '014562');

-- Restaurante (10)
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'La Mama', 'Str. Barbu Vacarescu 3, Bucuresti', '0213182626', 4.5, 'Traditional romanesc');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Pizza Hut Unirii', 'Piata Unirii 1, Bucuresti', '0213201111', 4.2, 'Pizza');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'KFC Vitan', 'Bd. Vitan 55-59, Bucuresti', '0213457890', 4.0, 'Fast-food');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Sushi Master', 'Calea Victoriei 120, Bucuresti', '0214567891', 4.7, 'Sushi');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Trattoria Il Calcio', 'Str. Franceza 62, Bucuresti', '0213334455', 4.6, 'Italian');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Dristor Kebap', 'Piata Dristor, Bucuresti', '0317890123', 4.3, 'Kebab');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Hanu Berarilor', 'Str. Stavropoleos 3, Bucuresti', '0213137808', 4.4, 'Traditional romanesc');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'City Grill', 'Bd. Nicolae Balcescu 27, Bucuresti', '0213121314', 4.5, 'Gratar');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Noodle Pack', 'Calea Dorobantilor 5-7, Bucuresti', '0314567890', 4.2, 'Asiatic');
INSERT INTO Restaurante VALUES (seq_restaurante.NEXTVAL, 'Caru cu Bere', 'Str. Stavropoleos 5, Bucuresti', '0213139600', 4.8, 'Traditional romanesc');

-- Produse (20)
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 1, 'Sarmale cu mamaliga', 35.00, 'Sarmale traditionale', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 1, 'Mici cu mustar', 28.00, '10 mici cu mustar', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 2, 'Pizza Margherita', 32.00, 'Pizza clasica', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 2, 'Pizza Pepperoni', 38.00, 'Pizza cu pepperoni', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 3, 'Bucket 10 aripioare', 45.00, 'Aripioare picante', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 3, 'Twister meniu', 27.00, 'Twister cu cartofi', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 4, 'Sushi mix 24 bucati', 89.00, 'Mix de sushi', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 4, 'California roll', 42.00, '8 bucati California', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 5, 'Paste Carbonara', 38.00, 'Paste cu bacon', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 5, 'Pizza Quattro Stagioni', 45.00, 'Pizza 4 topping', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 6, 'Kebab mare', 22.00, 'Kebab cu salata', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 6, 'Shaorma mare', 20.00, 'Shaorma cu pui', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 7, 'Tochitura moldoveneasca', 42.00, 'Tochitura cu mamaliga', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 7, 'Ciolan afumat', 48.00, 'Ciolan cu fasole', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 8, 'Cotlet porc', 45.00, 'Cotlet la gratar', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 8, 'Piept pui', 38.00, 'Piept cu legume', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 9, 'Pad Thai', 32.00, 'Taitei thailandezi', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 9, 'Ramen pui', 28.00, 'Supa ramen', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 10, 'Tochitura ardeleneasca', 52.00, 'Tochitura cu carnati', 'D');
INSERT INTO Produse VALUES (seq_produse.NEXTVAL, 10, 'Gulas unguresc', 46.00, 'Gulas cu galuste', 'D');

-- Comenzi (18)
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 1, 1, 1, TO_DATE('2024-05-10 12:30', 'YYYY-MM-DD HH24:MI'), 63.00, 'card', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 2, 2, 3, TO_DATE('2024-05-11 19:15', 'YYYY-MM-DD HH24:MI'), 70.00, 'online', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 3, 3, 4, TO_DATE('2024-05-12 13:45', 'YYYY-MM-DD HH24:MI'), 72.00, 'cash', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 4, 4, 5, TO_DATE('2024-05-13 20:00', 'YYYY-MM-DD HH24:MI'), 131.00, 'card', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 5, 5, 6, TO_DATE('2024-05-14 14:20', 'YYYY-MM-DD HH24:MI'), 83.00, 'online', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 6, 6, 7, TO_DATE('2024-05-14 18:30', 'YYYY-MM-DD HH24:MI'), 42.00, 'cash', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 7, 7, 8, TO_DATE('2024-05-15 12:00', 'YYYY-MM-DD HH24:MI'), 90.00, 'card', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 8, 8, 9, TO_DATE('2024-05-15 19:45', 'YYYY-MM-DD HH24:MI'), 83.00, 'online', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 9, 9, 10, TO_DATE('2024-05-16 13:15', 'YYYY-MM-DD HH24:MI'), 60.00, 'cash', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 10, 10, 11, TO_DATE('2024-05-16 20:30', 'YYYY-MM-DD HH24:MI'), 98.00, 'card', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 1, 1, 2, TO_DATE('2024-05-17 12:45', 'YYYY-MM-DD HH24:MI'), 56.00, 'online', 'in_livrare');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 11, 2, 12, SYSDATE, 64.00, 'card', 'in_preparare');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 12, 3, 13, SYSDATE, 52.00, 'cash', 'plasata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 13, 4, 14, SYSDATE, 89.00, 'online', 'plasata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 14, 5, 15, SYSDATE, 45.00, 'card', 'plasata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 3, 6, 17, TO_DATE('2024-05-14 19:00', 'YYYY-MM-DD HH24:MI'), 40.00, 'online', 'anulata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 5, 8, 6, TO_DATE('2024-05-12 14:00', 'YYYY-MM-DD HH24:MI'), 45.00, 'cash', 'livrata');
INSERT INTO Comenzi VALUES (seq_comenzi.NEXTVAL, 10, 9, 18, TO_DATE('2024-05-16 14:45', 'YYYY-MM-DD HH24:MI'), 32.00, 'card', 'livrata');

-- Detalii_Comanda (20)
INSERT INTO Detalii_Comanda VALUES (1, 1, 1, 35.00, 35.00);
INSERT INTO Detalii_Comanda VALUES (1, 2, 1, 28.00, 28.00);
INSERT INTO Detalii_Comanda VALUES (2, 3, 1, 32.00, 32.00);
INSERT INTO Detalii_Comanda VALUES (2, 4, 1, 38.00, 38.00);
INSERT INTO Detalii_Comanda VALUES (3, 5, 1, 45.00, 45.00);
INSERT INTO Detalii_Comanda VALUES (3, 6, 1, 27.00, 27.00);
INSERT INTO Detalii_Comanda VALUES (4, 7, 1, 89.00, 89.00);
INSERT INTO Detalii_Comanda VALUES (4, 8, 1, 42.00, 42.00);
INSERT INTO Detalii_Comanda VALUES (5, 9, 1, 38.00, 38.00);
INSERT INTO Detalii_Comanda VALUES (5, 10, 1, 45.00, 45.00);
INSERT INTO Detalii_Comanda VALUES (6, 11, 1, 22.00, 22.00);
INSERT INTO Detalii_Comanda VALUES (6, 12, 1, 20.00, 20.00);
INSERT INTO Detalii_Comanda VALUES (7, 13, 1, 42.00, 42.00);
INSERT INTO Detalii_Comanda VALUES (7, 14, 1, 48.00, 48.00);
INSERT INTO Detalii_Comanda VALUES (8, 15, 1, 45.00, 45.00);
INSERT INTO Detalii_Comanda VALUES (8, 16, 1, 38.00, 38.00);
INSERT INTO Detalii_Comanda VALUES (9, 17, 1, 32.00, 32.00);
INSERT INTO Detalii_Comanda VALUES (9, 18, 1, 28.00, 28.00);
INSERT INTO Detalii_Comanda VALUES (10, 19, 1, 52.00, 52.00);
INSERT INTO Detalii_Comanda VALUES (10, 20, 1, 46.00, 46.00);

-- Curieri (8)
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Vasile', 'Ion', '0741111111', 4.8, 'D');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Andrei', 'Mihai', '0742222222', 4.6, 'D');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Constantin', 'Gheorghe', '0743333333', 4.7, 'D');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Ionut', 'Daniel', '0744444444', 4.5, 'D');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Marian', 'Alexandru', '0745555555', 4.9, 'D');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Florin', 'Cristian', '0746666666', 4.4, 'D');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Adrian', 'Bogdan', '0747777777', 4.3, 'I');
INSERT INTO Curieri VALUES (seq_curieri.NEXTVAL, 'Catalin', 'Stefan', '0748888888', 4.6, 'D');

-- Vehicule (6)
INSERT INTO Vehicule VALUES (seq_vehicule.NEXTVAL, 'B-01-ABC', 'bicicleta', 3);
INSERT INTO Vehicule VALUES (seq_vehicule.NEXTVAL, 'B-02-DEF', 'scuter', 5);
INSERT INTO Vehicule VALUES (seq_vehicule.NEXTVAL, 'B-03-GHI', 'scuter', 5);
INSERT INTO Vehicule VALUES (seq_vehicule.NEXTVAL, 'B-04-JKL', 'masina', 10);
INSERT INTO Vehicule VALUES (seq_vehicule.NEXTVAL, 'B-05-MNO', 'bicicleta', 3);
INSERT INTO Vehicule VALUES (seq_vehicule.NEXTVAL, 'B-06-PQR', 'scuter', 5);

-- Preluare_Comanda (12)
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 1, 2, 1, TO_DATE('2024-05-10 12:45', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-10 13:15', 'YYYY-MM-DD HH24:MI'), 3.5);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 2, 3, 2, TO_DATE('2024-05-11 19:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-11 20:00', 'YYYY-MM-DD HH24:MI'), 5.2);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 3, 4, 3, TO_DATE('2024-05-12 14:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-12 14:35', 'YYYY-MM-DD HH24:MI'), 4.8);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 4, 2, 4, TO_DATE('2024-05-13 20:15', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-13 20:50', 'YYYY-MM-DD HH24:MI'), 6.1);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 5, 3, 5, TO_DATE('2024-05-14 14:35', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-14 15:10', 'YYYY-MM-DD HH24:MI'), 4.3);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 1, 6, 6, TO_DATE('2024-05-14 18:45', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-14 19:15', 'YYYY-MM-DD HH24:MI'), 3.9);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 6, 5, 7, TO_DATE('2024-05-15 12:15', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-15 12:55', 'YYYY-MM-DD HH24:MI'), 7.2);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 8, 2, 8, TO_DATE('2024-05-15 20:00', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-15 20:40', 'YYYY-MM-DD HH24:MI'), 5.7);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 2, 3, 9, TO_DATE('2024-05-16 13:30', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-16 14:05', 'YYYY-MM-DD HH24:MI'), 4.5);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 3, 4, 10, TO_DATE('2024-05-16 20:45', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-16 21:20', 'YYYY-MM-DD HH24:MI'), 6.3);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 4, 6, 11, TO_DATE('2024-05-17 13:00', 'YYYY-MM-DD HH24:MI'), NULL, 5.1);
INSERT INTO Preluare_Comanda VALUES (seq_preluare.NEXTVAL, 5, 2, 17, TO_DATE('2024-05-12 14:15', 'YYYY-MM-DD HH24:MI'), TO_DATE('2024-05-12 14:50', 'YYYY-MM-DD HH24:MI'), 4.2);

-- Promotii (6)
INSERT INTO Promotii VALUES (seq_promotii.NEXTVAL, 1, 'LAMAMA15', 'Reducere 15%', 15.00, TO_DATE('2024-05-01', 'YYYY-MM-DD'), TO_DATE('2024-05-31', 'YYYY-MM-DD'));
INSERT INTO Promotii VALUES (seq_promotii.NEXTVAL, 2, 'PIZZA20', 'Reducere 20% pizza', 20.00, TO_DATE('2024-05-10', 'YYYY-MM-DD'), TO_DATE('2024-05-25', 'YYYY-MM-DD'));
INSERT INTO Promotii VALUES (seq_promotii.NEXTVAL, 4, 'SUSHI10', 'Reducere 10%', 10.00, TO_DATE('2024-05-05', 'YYYY-MM-DD'), TO_DATE('2024-05-20', 'YYYY-MM-DD'));
INSERT INTO Promotii VALUES (seq_promotii.NEXTVAL, 7, 'HANU25', 'Reducere 25% weekend', 25.00, TO_DATE('2024-05-15', 'YYYY-MM-DD'), TO_DATE('2024-05-31', 'YYYY-MM-DD'));
INSERT INTO Promotii VALUES (seq_promotii.NEXTVAL, 8, 'GRATAR10', 'Reducere 10% gratar', 10.00, TO_DATE('2024-05-12', 'YYYY-MM-DD'), TO_DATE('2024-05-26', 'YYYY-MM-DD'));
INSERT INTO Promotii VALUES (seq_promotii.NEXTVAL, 10, 'CARU20', 'Reducere 20%', 20.00, TO_DATE('2024-05-10', 'YYYY-MM-DD'), TO_DATE('2024-05-24', 'YYYY-MM-DD'));

-- Utilizari_Promotii (4)
INSERT INTO Utilizari_Promotii VALUES (seq_utilizari.NEXTVAL, 2, 2, 14.00, TO_DATE('2024-05-11', 'YYYY-MM-DD'));
INSERT INTO Utilizari_Promotii VALUES (seq_utilizari.NEXTVAL, 3, 4, 13.10, TO_DATE('2024-05-13', 'YYYY-MM-DD'));
INSERT INTO Utilizari_Promotii VALUES (seq_utilizari.NEXTVAL, 4, 7, 22.50, TO_DATE('2024-05-15', 'YYYY-MM-DD'));
INSERT INTO Utilizari_Promotii VALUES (seq_utilizari.NEXTVAL, 5, 8, 8.30, TO_DATE('2024-05-15', 'YYYY-MM-DD'));

-- Recenzii (10)
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 1, 1, 1, 5, 'Mancare excelenta!', TO_DATE('2024-05-10', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 2, 2, 2, 4, 'Pizza buna', TO_DATE('2024-05-11', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 3, 3, 3, 4, 'Aripioare perfecte', TO_DATE('2024-05-12', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 4, 4, 4, 5, 'Cel mai bun sushi!', TO_DATE('2024-05-13', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 5, 5, 5, 4, 'Paste foarte bune', TO_DATE('2024-05-14', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 6, 6, 6, 5, 'Shaorma delicioasa', TO_DATE('2024-05-14', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 7, 7, 7, 5, 'Tochitura exceptionala', TO_DATE('2024-05-15', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 8, 8, 8, 4, 'Gratar foarte bun', TO_DATE('2024-05-15', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 9, 9, 9, 4, 'Pad Thai autentic', TO_DATE('2024-05-16', 'YYYY-MM-DD'));
INSERT INTO Recenzii VALUES (seq_recenzii.NEXTVAL, 10, 10, 10, 5, 'Gulas exceptional!', TO_DATE('2024-05-16', 'YYYY-MM-DD'));

-- Plangeri (5)
INSERT INTO Plangeri VALUES (seq_plangeri.NEXTVAL, 7, 7, 6, 'intarziere', 'Intarziere 30 minute', 'rezolvata', TO_DATE('2024-05-15', 'YYYY-MM-DD'), TO_DATE('2024-05-16', 'YYYY-MM-DD'));
INSERT INTO Plangeri VALUES (seq_plangeri.NEXTVAL, 3, 16, NULL, 'altele', 'Comanda anulata', 'deschisa', TO_DATE('2024-05-14', 'YYYY-MM-DD'), NULL);
INSERT INTO Plangeri VALUES (seq_plangeri.NEXTVAL, 3, 3, 3, 'intarziere', 'Intarziere 45 minute', 'inchisa', TO_DATE('2024-05-12', 'YYYY-MM-DD'), TO_DATE('2024-05-13', 'YYYY-MM-DD'));
INSERT INTO Plangeri VALUES (seq_plangeri.NEXTVAL, 9, 9, 2, 'calitate_produs', 'Mancare rece', 'rezolvata', TO_DATE('2024-05-16', 'YYYY-MM-DD'), TO_DATE('2024-05-17', 'YYYY-MM-DD'));
INSERT INTO Plangeri VALUES (seq_plangeri.NEXTVAL, 8, 8, 8, 'comportament_curier', 'Curier nepoliticos', 'in_rezolvare', TO_DATE('2024-05-15', 'YYYY-MM-DD'), NULL);

-- Verificare
SELECT 'Clienti' AS Tabel, COUNT(*) AS Nr FROM Clienti UNION ALL
SELECT 'Adrese_Clienti', COUNT(*) FROM Adrese_Clienti UNION ALL
SELECT 'Restaurante', COUNT(*) FROM Restaurante UNION ALL
SELECT 'Produse', COUNT(*) FROM Produse UNION ALL
SELECT 'Comenzi', COUNT(*) FROM Comenzi UNION ALL
SELECT 'Detalii_Comanda', COUNT(*) FROM Detalii_Comanda UNION ALL
SELECT 'Curieri', COUNT(*) FROM Curieri UNION ALL
SELECT 'Vehicule', COUNT(*) FROM Vehicule UNION ALL
SELECT 'Preluare_Comanda', COUNT(*) FROM Preluare_Comanda UNION ALL
SELECT 'Promotii', COUNT(*) FROM Promotii UNION ALL
SELECT 'Utilizari_Promotii', COUNT(*) FROM Utilizari_Promotii UNION ALL
SELECT 'Recenzii', COUNT(*) FROM Recenzii UNION ALL
SELECT 'Plangeri', COUNT(*) FROM Plangeri;


