---CERERILE DE LA PUNCTUL 12

-- Cererea 1
-- Subpuncte acoperite:
-- a) Subcerere SINCRONIZATA in WHERE EXISTS (depinde de r.id_restaurant) — 1 tabel
-- c) GROUP BY + COUNT/AVG/MIN + HAVING cu subcerere NESINCRONIZATA in 3 tabele
--    (Comenzi c3 -> Clienti cl -> Restaurante r2)
-- d) ORDER BY + NVL + DECODE in aceeasi cerere
-- e) UPPER, SUBSTR (siruri); TO_CHAR, MONTHS_BETWEEN (date); CASE pt status

-- Ideea: vreau sa vad care restaurante au cele mai multe comenzi livrate si sa-mi dea 
-- niste stats despre ele. Ma intereseaza doar alea care au valoare medie mai mare decat 
-- media globala (aka nu luam restaurantele slabe).

SELECT 
    r.nume AS restaurant,
    UPPER(SUBSTR(r.categorie, 1, 10)) AS categorie,
    COUNT(c.id_comanda) AS total_comenzi,
    NVL(ROUND(AVG(c.valoare_totala), 2), 0) AS valoare_medie,
    DECODE(r.rating_mediu, 5, 'Excelent', 4, 'Bun', 'Mediu') AS rating,
    TO_CHAR(MIN(c.data_comanda), 'DD-MON-YYYY') AS prima_comanda,
    ROUND(MONTHS_BETWEEN(SYSDATE, MIN(c.data_comanda)), 1) AS luni_activitate,
    CASE 
        WHEN COUNT(c.id_comanda) >= 3 THEN 'Popular'
        ELSE 'Standard'
    END AS status
FROM Restaurante r
INNER JOIN Comenzi c ON r.id_restaurant = c.id_restaurant
INNER JOIN Recenzii rec ON c.id_restaurant = rec.id_restaurant
WHERE EXISTS (
    SELECT 1 
    FROM Comenzi c2
    WHERE c2.id_restaurant = r.id_restaurant
    AND c2.status = 'livrata'
)
GROUP BY r.nume, r.categorie, r.rating_mediu
HAVING AVG(c.valoare_totala) > (
    SELECT AVG(c3.valoare_totala)
    FROM Comenzi c3
    INNER JOIN Clienti cl ON c3.id_client = cl.id_client
    INNER JOIN Restaurante r2 ON c3.id_restaurant = r2.id_restaurant
    WHERE c3.status = 'livrata'
)
ORDER BY COUNT(c.id_comanda) DESC;


-- Cererea 2
-- Subpuncte acoperite:
-- a) Subcerere SINCRONIZATA in WHERE EXISTS (depinde de c.id_client,
--    2 tabele: Comenzi co -> Recenzii r)
-- b) Subcerere NESINCRONIZATA in FROM: agreg Comenzi GROUP BY id_client,
--    aliasata "stats" — independenta de context
-- e) || + LOWER (siruri); TRUNC, ADD_MONTHS (date); CASE pt VIP/Standard

-- Ideea: gasesc clientii care au comandat de mai multe ori SI au lasat recenzii (deci sunt engaged).
-- Vreau sa vad cati bani au cheltuit in total si de cat timp sunt membri.

SELECT 
    c.nume || ' ' || c.prenume AS client,
    LOWER(c.email) AS email,
    stats.numar_comenzi,
    stats.valoare_totala,
    TRUNC(SYSDATE - c.data_inregistrare) AS zile_membru,
    ADD_MONTHS(c.data_inregistrare, 6) AS data_review,
    CASE 
        WHEN stats.numar_comenzi >= 3 THEN 'VIP'
        ELSE 'Standard'
    END AS categorie
FROM Clienti c
INNER JOIN (
    SELECT 
        id_client,
        COUNT(*) AS numar_comenzi,
        SUM(valoare_totala) AS valoare_totala
    FROM Comenzi
    WHERE status = 'livrata'
    GROUP BY id_client
) stats ON c.id_client = stats.id_client
WHERE EXISTS (
    SELECT 1
    FROM Comenzi co
    INNER JOIN Recenzii r ON co.id_comanda = r.id_comanda
    WHERE co.id_client = c.id_client
)
ORDER BY stats.numar_comenzi DESC;


-- Cererea 3
-- Subpuncte acoperite:
-- a) Subcerere SINCRONIZATA in WHERE EXISTS (depinde de s.id_curier,
--    3 tabele: Preluare_Comanda pc2 -> Comenzi c -> Restaurante r)
-- d) ORDER BY + NVL + DECODE in aceeasi cerere
-- e) || (siruri); CASE pt evaluare
-- f) WITH clause: "stats_curieri"

-- Ideea: vreau sa vad care curieri au cele mai multe livrari si cat de bun e rating-ul lor.
-- Folosesc WITH (CTE) ca sa nu repet logica de calculat statistici.

WITH stats_curieri AS (
    SELECT 
        cur.id_curier,
        cur.nume || ' ' || cur.prenume AS nume_complet,
        COUNT(pc.id_preluare) AS total_livrari,
        ROUND(AVG(pc.distanta_km), 2) AS distanta_medie,
        cur.rating_mediu
    FROM Curieri cur
    INNER JOIN Preluare_Comanda pc ON cur.id_curier = pc.id_curier
    GROUP BY cur.id_curier, cur.nume, cur.prenume, cur.rating_mediu
)
SELECT 
    s.nume_complet,
    s.total_livrari,
    NVL(s.distanta_medie, 0) AS distanta_medie,
    s.rating_mediu,
    DECODE(SIGN(s.total_livrari - 3), 1, 'Experimentat', 'Nou') AS nivel,
    CASE 
        WHEN s.rating_mediu >= 4.5 THEN 'Excelent'
        ELSE 'Bun'
    END AS evaluare
FROM stats_curieri s
WHERE EXISTS (
    SELECT 1
    FROM Preluare_Comanda pc2
    INNER JOIN Comenzi c ON pc2.id_comanda = c.id_comanda
    INNER JOIN Restaurante r ON c.id_restaurant = r.id_restaurant
    WHERE pc2.id_curier = s.id_curier
)
ORDER BY s.total_livrari DESC;


-- Cererea 4
-- Subpuncte acoperite:
-- a) Subcerere SINCRONIZATA in WHERE EXISTS (depinde de vanzari.nume_produs,
--    2 tabele: Produse p2 -> Restaurante r)
-- b) Subcerere NESINCRONIZATA in FROM: join Produse -> Detalii_Comanda -> Comenzi,
--    GROUP BY produs, aliasata "vanzari" — 3 tabele, independenta de context
-- e) SUBSTR (siruri); TO_CHAR, MONTHS_BETWEEN (date); CASE pt Bestseller/Standard

-- Ideea: vreau sa vad ce produse se vand cel mai mult si de cand sunt pe piata.
-- Ma intereseaza doar produsele care au fost vandute efectiv (comenzi livrate).

SELECT 
    vanzari.nume_produs,
    SUBSTR(vanzari.descriere, 1, 30) AS descriere,
    vanzari.pret,
    vanzari.cantitate_vanduta,
    TO_CHAR(vanzari.prima_vanzare, 'Month YYYY') AS luna,
    ROUND(MONTHS_BETWEEN(SYSDATE, vanzari.prima_vanzare), 0) AS luni,
    CASE 
        WHEN vanzari.cantitate_vanduta >= 3 THEN 'Bestseller'
        ELSE 'Standard'
    END AS categorie
FROM (
    SELECT 
        p.nume AS nume_produs,
        p.descriere,
        p.pret,
        COUNT(*) AS cantitate_vanduta,
        MIN(c.data_comanda) AS prima_vanzare
    FROM Produse p
    INNER JOIN Detalii_Comanda dc ON p.id_produs = dc.id_produs
    INNER JOIN Comenzi c ON dc.id_comanda = c.id_comanda
    WHERE c.status = 'livrata'
    GROUP BY p.nume, p.descriere, p.pret
) vanzari
WHERE EXISTS (
    SELECT 1
    FROM Produse p2
    INNER JOIN Restaurante r ON p2.id_restaurant = r.id_restaurant
    WHERE p2.nume = vanzari.nume_produs
)
ORDER BY vanzari.cantitate_vanduta DESC;


-- Cererea 5
-- Subpuncte acoperite:
-- a) Subcerere SINCRONIZATA in WHERE EXISTS (depinde de c.id_comanda,
--    1 tabel: Detalii_Comanda dc)
-- c) GROUP BY + COUNT + HAVING COUNT(*) > 0
-- d) ORDER BY + NVL + DECODE in aceeasi cerere
-- e) || (siruri); TO_CHAR, ROUND(SYSDATE - data) (date); CASE pt urgenta
-- f) WITH clause: "plangeri_count"

-- Ideea: vreau sa vad care comenzi au avut probleme (plangeri) si sa le prioritizez.
-- Folosesc WITH sa numar plangerile per comanda, apoi joinuiesc cu comenzile ca sa vad contextul.

WITH plangeri_count AS (
    SELECT 
        id_comanda,
        COUNT(*) AS nr_plangeri
    FROM Plangeri
    GROUP BY id_comanda
)
SELECT 
    c.id_comanda,
    cl.nume || ' ' || cl.prenume AS client,
    r.nume AS restaurant,
    c.valoare_totala,
    TO_CHAR(c.data_comanda, 'DD/MM/YYYY') AS data_formatata,
    NVL(p.nr_plangeri, 0) AS plangeri,
    DECODE(c.status, 'livrata', 'OK', 'anulata', 'Anulat', 'In curs') AS status_desc,
    ROUND(SYSDATE - c.data_comanda, 0) AS zile_vechime,
    CASE 
        WHEN NVL(p.nr_plangeri, 0) >= 1 THEN 'Prioritate'
        ELSE 'Normal'
    END AS urgenta
FROM Comenzi c
INNER JOIN Clienti cl ON c.id_client = cl.id_client
INNER JOIN Restaurante r ON c.id_restaurant = r.id_restaurant
LEFT JOIN plangeri_count p ON c.id_comanda = p.id_comanda
WHERE EXISTS (
    SELECT 1
    FROM Detalii_Comanda dc
    WHERE dc.id_comanda = c.id_comanda
)
GROUP BY c.id_comanda, cl.nume, cl.prenume, r.nume, c.valoare_totala, 
         c.data_comanda, c.status, p.nr_plangeri
HAVING COUNT(*) > 0
ORDER BY NVL(p.nr_plangeri, 0) DESC;

COMMIT;




-- CERINTA 13 PENTRU PROIECT

-- UPDATE 1: Recalculez rating-ul mediu al restaurantelor pe baza recenziilor existente
-- Folosesc subcerere corelata (sincronizata) care calculeaza media rating-urilor
-- pentru fiecare restaurant in parte

UPDATE Restaurante r
SET r.rating_mediu = (
    SELECT AVG(rec.rating)
    FROM Recenzii rec
    WHERE rec.id_restaurant = r.id_restaurant
)
WHERE EXISTS (
    SELECT 1
    FROM Recenzii rec2
    WHERE rec2.id_restaurant = r.id_restaurant
);

-- Verifica rezultatul
SELECT nume, rating_mediu 
FROM Restaurante 
WHERE rating_mediu IS NOT NULL
ORDER BY rating_mediu DESC;



-- UPDATE 2: Recalculez rating-ul curierilor pe baza recenziilor comenzilor pe care le-au livrat
-- Folosesc subcerere cu JOIN intre 3 tabele: Preluare_Comanda -> Comenzi -> Recenzii

UPDATE Curieri cur
SET cur.rating_mediu = (
    SELECT AVG(r.rating)
    FROM Preluare_Comanda pc
    INNER JOIN Comenzi c ON pc.id_comanda = c.id_comanda
    INNER JOIN Recenzii r ON c.id_comanda = r.id_comanda
    WHERE pc.id_curier = cur.id_curier
    AND c.status = 'livrata'
)
WHERE EXISTS (
    SELECT 1
    FROM Preluare_Comanda pc2
    INNER JOIN Comenzi c2 ON pc2.id_comanda = c2.id_comanda
    INNER JOIN Recenzii r2 ON c2.id_comanda = r2.id_comanda
    WHERE pc2.id_curier = cur.id_curier
    AND c2.status = 'livrata'
);

-- Verifica rezultatul
SELECT nume || ' ' || prenume AS curier, rating_mediu 
FROM Curieri 
WHERE rating_mediu IS NOT NULL
ORDER BY rating_mediu DESC;



-- DELETE: Sterg produsele marcate ca indisponibile care nu au fost vandute 
-- in ultimele 6 luni (sa zicem ca fac curat in baza de date)
-- Folosesc subcerere care verifica daca exista vanzari recente

DELETE FROM Produse p
WHERE p.disponibil = 'I'
AND NOT EXISTS (
    SELECT 1
    FROM Detalii_Comanda dc
    INNER JOIN Comenzi c ON dc.id_comanda = c.id_comanda
    WHERE dc.id_produs = p.id_produs
    AND c.data_comanda >= ADD_MONTHS(SYSDATE, -6)
    AND c.status = 'livrata'
);

-- Verifica ce produse au ramas
SELECT nume, disponibil 
FROM Produse 
WHERE disponibil = 'I'
ORDER BY nume;



-- CERINTA 14 PTR PROIECT


-- Creez o vizualizare complexa care combina mai multe tabele pentru a oferi si dau cate un exemplu de operatie LMD permisa si nepermisa pe view ul meu 
-- un rezumat al comenzilor cu informatii despre client, restaurant si curier

-- In principiu Oracle permite o operatie LMD pe view doar daca poate sa o translateze fara ambiguitate pe un singur tabel de baza


CREATE OR REPLACE VIEW v_rezumat_comenzi AS
SELECT 
    c.id_comanda,
    cl.nume || ' ' || cl.prenume AS client_complet,
    cl.email AS email_client,
    r.nume AS restaurant,
    r.categorie AS categorie_restaurant,
    c.valoare_totala,
    c.status,
    c.data_comanda,
    NVL(cur.nume || ' ' || cur.prenume, 'Neasignat') AS curier,
    NVL(pc.distanta_km, 0) AS distanta_km
FROM Comenzi c
INNER JOIN Clienti cl ON c.id_client = cl.id_client
INNER JOIN Restaurante r ON c.id_restaurant = r.id_restaurant
LEFT JOIN Preluare_Comanda pc ON c.id_comanda = pc.id_comanda
LEFT JOIN Curieri cur ON pc.id_curier = cur.id_curier;


SELECT table_name FROM user_tables ORDER BY table_name;
-- Verifica vizualizarea
SELECT * FROM v_rezumat_comenzi;

-- UPDATE PERMIS: actualizez status-ul unei comenzi
-- E permis pentru ca actualizez O SINGURA COLOANA dintr-UN SINGUR TABEL (Comenzi)
-- si acea coloana nu e cheie primara, nu are subcereri, etc.

UPDATE v_rezumat_comenzi
SET status = 'livrata'
WHERE id_comanda = 11;

-- Verifica
SELECT id_comanda, status FROM Comenzi WHERE id_comanda = 11;


-- INSERT NEPERMIS: incerc sa inserez un rand nou in vizualizare
-- Asta NU functioneaza pentru ca vizualizarea combina mai multe tabele
-- si Oracle nu stie unde sa puna datele

INSERT INTO v_rezumat_comenzi (
    id_comanda, client_complet, email_client, restaurant, 
    categorie_restaurant, valoare_totala, status, data_comanda
)
VALUES (
    100, 'Test User', 'test@email.com', 'Pizza Hut Unirii',
    'Pizza', 50.00, 'plasata', SYSDATE
);

-- Eroare asteptata: ORA-01776: cannot modify more than one base table through a join view




-- CEREREA 15 A PROIECTULUI 

-- Cererea 15.1: OUTER JOIN pe 4 tabele (Restaurante, Comenzi, Preluare_Comanda, Plangeri)
-- Folosesc LEFT JOIN ca sa pastrez TOATE restaurantele, chiar si cele fara comenzi/livrari/plangeri

SELECT 
    r.nume AS restaurant,
    r.categorie,
    NVL(TO_CHAR(c.id_comanda), 'Fara comenzi') AS comanda,
    NVL(c.valoare_totala, 0) AS valoare,
    NVL(c.status, 'N/A') AS status_comanda,
    NVL(cur.nume || ' ' || cur.prenume, 'Nepreluata') AS curier,
    NVL(p.tip_plangere, 'Fara plangeri') AS plangere
FROM Restaurante r
LEFT OUTER JOIN Comenzi c ON r.id_restaurant = c.id_restaurant
LEFT OUTER JOIN Preluare_Comanda pc ON c.id_comanda = pc.id_comanda
LEFT OUTER JOIN Curieri cur ON pc.id_curier = cur.id_curier
LEFT OUTER JOIN Plangeri p ON c.id_comanda = p.id_comanda
ORDER BY r.nume, c.id_comanda;


-- Cererea 15.2: DIVISION - clienti care au comandat de la TOATE restaurantele traditionale
-- Logica: NU exista niciun restaurant traditional pentru care clientul sa NU fi facut comanda

SELECT DISTINCT 
    cl.id_client,
    cl.nume || ' ' || cl.prenume AS client_complet
FROM Clienti cl
WHERE NOT EXISTS (
    -- Pentru fiecare client, caut restaurantele traditionale...
    SELECT r.id_restaurant
    FROM Restaurante r
    WHERE r.categorie = 'Traditional romanesc'
    AND NOT EXISTS (
        -- ...la care clientul NU a comandat
        SELECT 1
        FROM Comenzi c
        WHERE c.id_client = cl.id_client
        AND c.id_restaurant = r.id_restaurant
    )
);


-- Cererea 15.3: TOP-N analysis - Top 3 cele mai vandute produse
-- Folosesc subcerere cu ORDER BY + ROWNUM pentru limitare la primele 3 rezultate

SELECT *
FROM (
    SELECT 
        p.nume AS produs,
        r.nume AS restaurant,
        p.pret,
        SUM(dc.cantitate) AS total_vandut,
        SUM(dc.subtotal) AS venit_total,
        COUNT(DISTINCT dc.id_comanda) AS numar_comenzi,
        RANK() OVER (ORDER BY SUM(dc.cantitate) DESC) AS pozitie
    FROM Produse p
    INNER JOIN Restaurante r ON p.id_restaurant = r.id_restaurant
    INNER JOIN Detalii_Comanda dc ON p.id_produs = dc.id_produs
    INNER JOIN Comenzi c ON dc.id_comanda = c.id_comanda
    WHERE c.status = 'livrata'
    GROUP BY p.nume, r.nume, p.pret
    ORDER BY total_vandut DESC
)
WHERE ROWNUM <= 3;

 
-- PUNCTUL 16: OPTIMIZAREA UNEI CERERI

-- CEREREA NEOPTIMIZATA (sintaxa veche cu produs cartezian)
-- Cost mare: produs cartezian 15 x 18 x 10 = 2700 randuri intermediare
SELECT cl.nume, cl.prenume, c.valoare_totala
FROM Clienti cl, Comenzi c, Restaurante r
WHERE cl.id_client = c.id_client
  AND c.id_restaurant = r.id_restaurant
  AND r.categorie = 'Pizza'
  AND c.status = 'livrata';


-- CEREREA OPTIMIZATA (cu INNER JOIN si selectii push-down)
-- Cost mic: ~22 randuri intermediare
SELECT cl.nume, cl.prenume, c.valoare_totala
FROM Clienti cl
INNER JOIN Comenzi c ON cl.id_client = c.id_client 
                     AND c.status = 'livrata'
INNER JOIN Restaurante r ON c.id_restaurant = r.id_restaurant 
                         AND r.categorie = 'Pizza';