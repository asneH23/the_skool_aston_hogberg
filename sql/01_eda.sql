-- a) Antal ansökningar per utbildningsområde, sorterat på flest ansökningar

SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_ansokningar
FROM ansokningar
GROUP BY "Utbildningsområde"
ORDER BY antal_ansokningar DESC;

-- b) Antal BEVILJADE ansökningar per utbildningsområde

SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_beviljade
FROM ansokningar 
WHERE "Beslut" = 'Beviljad'
GROUP BY "Utbildningsområde"
ORDER BY antal_beviljade DESC;

-- c) Antal AVSLAGNA ansökningar per utbildningsområde

SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_avslagna
FROM ansokningar 
WHERE "Beslut" = 'Avslag'
GROUP BY "Utbildningsområde"
ORDER BY antal_avslagna DESC;

-- d) Antal BEVILJADE ansökningar per utbildningsnamn inom Data/IT
-- GROUP BY LOWER(TRIM()) för att slå ihop namn med stora och små bokstäver
-- och mellanslag på slutet. MIN() väljer ett av de ursprungliga namnen att visa.

SELECT
    MIN(TRIM("Utbildningsnamn")) AS utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE "Beslut" = 'Beviljad'
    AND "Utbildningsområde" = 'Data/IT'
GROUP BY LOWER(TRIM("Utbildningsnamn"))
ORDER BY antal_beviljade DESC, utbildningsnamn;

-- e) Antal AVSLAGNA ansökningar per utbildningsnamn inom Data/IT
-- Samma rensning av namn som i d.

SELECT
    MIN(TRIM("Utbildningsnamn")) AS utbildningsnamn,
    COUNT(*) AS antal_avslagna
FROM ansokningar
WHERE "Beslut" = 'Avslag'
    AND "Utbildningsområde" = 'Data/IT'
GROUP BY LOWER(TRIM("Utbildningsnamn"))
ORDER BY antal_avslagna DESC, utbildningsnamn;

-- f) Antal BEVILJADE ansökningar per utbildningsanordnare
-- administrativ enhet & utbildningsnamn, inom Data/IT
-- Samma rensning av namn som i d.

SELECT
    "Utbildningsanordnare administrativ enhet",
    MIN(TRIM("Utbildningsnamn")) AS utbildningsnamn,
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE "Beslut" = 'Beviljad'
    AND "Utbildningsområde" = 'Data/IT'
GROUP BY "Utbildningsanordnare administrativ enhet", LOWER(TRIM("Utbildningsnamn"))
ORDER BY antal_beviljade DESC, "Utbildningsanordnare administrativ enhet";

-- g) Topp 5 län efter antal beviljade ansökningar
-- "Flera kommuner" är inte ett riktigt län men den innebär utbildningar som
-- bedrivs i flera kommuner

SELECT
    "Län",
    COUNT(*) AS antal_beviljade
FROM ansokningar
WHERE "Beslut" = 'Beviljad'
    AND "Län" <> 'Flera kommuner'
GROUP BY "Län"
ORDER BY antal_beviljade DESC
LIMIT 5;

-- h) Andel distans och andel bundna utbildningar inom respektive utbildningsområde
-- COUNT(*) FILTER räknar bara raderna som uppfyller villkoret.

SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_ansokningar,
    ROUND(100.0 * COUNT(*) FILTER (WHERE "Studieform" = 'Distans') / COUNT(*), 1) AS andel_distans_procent,
    ROUND(100.0 * COUNT(*) FILTER (WHERE "Studieform" = 'Bunden') / COUNT(*), 1) AS andel_bunden_procent
FROM ansokningar
GROUP BY "Utbildningsområde"
ORDER BY andel_distans_procent DESC;

-- i) Antal utbildningar som innehåller ordet AI
-- Regex med \b (ordgräns) så att "AI" matchas som eget ord och inte
-- inuti andra ord, t.ex. "MAINTENANCE" eller "Trainee".
-- Samma utbildningsnamn kan finnas i flera ansökningar så därför visas både
-- antal ansökningar och antal unika utbildningsnamn.

SELECT
    COUNT(*) AS antal_ansokningar,
    COUNT(DISTINCT TRIM("Utbildningsnamn")) AS antal_unika_utbildningsnamn
FROM ansokningar
WHERE regexp_matches("Utbildningsnamn", '\bAI\b');
