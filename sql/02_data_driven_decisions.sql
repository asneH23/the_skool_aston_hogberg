-- Uppgift 2 - Datadrivna beslut
-- Tre frågor utöver uppgift 1, en per teknik: window function, set-operation, regex.


-- Fråga 1 (window function)
-- Vilka anordnare har flest beviljade ansökningar inom Data/IT, och vilken placering har de?
-- Detta är intressant för The Skool för att det visar vilka konkurrenter som är mest framgångsrika
-- i Data/IT och vilka The Skool kan lära sig av. RANK() OVER ger varje anordnare en placering
-- och de anordnare som har lika många beviljade får samma placering

SELECT
    "Utbildningsanordnare administrativ enhet",
    COUNT(*) AS antal_beviljade,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS placering
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
    AND "Beslut" = 'Beviljad'
GROUP BY "Utbildningsanordnare administrativ enhet"
ORDER BY placering, "Utbildningsanordnare administrativ enhet";


-- Fråga 2 (set-operation: EXCEPT)
-- Vilka län har ansökningar inom Data/IT men inga beviljade ansökningar?
-- Detta är intressant för The Skool för att det visar var i landet det är svårast att få en
-- Data/IT-utbildning beviljad och då vet The Skool var de bör undvika att ansöka.
-- Koden tar först alla län med Data/IT-ansökningar och drar sedan bort de län som fått något 
-- beviljat, det som blir kvar är länen där ingen ansökan har beviljats

SELECT DISTINCT "Län"
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'

EXCEPT

SELECT DISTINCT "Län"
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
    AND "Beslut" = 'Beviljad'

ORDER BY "Län";


-- Fråga 3 (regex)
-- Hur många Data/IT-ansökningar handlar om säkerhet, och hur många av dem beviljades?
-- Detta är intressant för The Skool för att IT-säkerhet är ett område där det finns behov på
-- arbetsmarknaden. Vi ser om utbildningar med säkerhet i namnet beviljas oftare än
-- Data/IT i genomsnitt (14,1 %). regexp_matches med (?i) hittar orden oavsett
-- stora/små bokstäver och fångar både svenska och engelska varianter.

SELECT
    COUNT(*) AS antal_ansokta,
    COUNT(*) FILTER (WHERE "Beslut" = 'Beviljad') AS antal_beviljade,
    ROUND(100.0 * COUNT(*) FILTER (WHERE "Beslut" = 'Beviljad') / COUNT(*), 1) AS beviljandegrad_procent
FROM ansokningar
WHERE "Utbildningsområde" = 'Data/IT'
    AND regexp_matches("Utbildningsnamn", '(?i)säkerhet|security|cyber');
