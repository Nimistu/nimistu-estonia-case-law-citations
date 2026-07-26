-- Estonian Case-Law Citation Network — export.
--
-- Node and edge tables only. NO judgment text and NO party names: a citation
-- index is ids, case numbers and § numbers, which keeps the publication clean
-- of personal data without needing an argument about it. Case numbers are
-- already public on Riigi Teataja and are what makes the set joinable.

\pset footer off

-- 1. Decisions (nodes)
\copy (SELECT k.id AS ruling_id, k.case_no, k.kohus AS court, CASE WHEN k.kohus ILIKE '%Riigikohus%' THEN 'riigikohus' WHEN k.kohus ILIKE '%Ringkonnakohus%' THEN 'ringkonnakohus' WHEN k.kohus ILIKE '%Halduskohus%' THEN 'halduskohus' WHEN k.kohus ILIKE '%Maakohus%' THEN 'maakohus' ELSE NULL END AS instance, CASE k.kohtuasi_liik WHEN 20011 THEN 'tsiviil' WHEN 20012 THEN 'haldus' WHEN 20009 THEN 'kriminaal' ELSE NULL END AS case_type, k.asja_kategooria AS category, COALESCE(k.lahendi_kuulutamise_aeg::date, k.pub_date::date) AS decision_date, split_part(k.case_no, '/', 1) AS case_root, k.cited_by_count, (k.content IS NOT NULL)::text AS has_full_text FROM kohtulahendid k WHERE k.case_no IS NOT NULL ORDER BY k.id) TO PROGRAM 'gzip > /tmp/cite/rulings.csv.gz' WITH (FORMAT csv, HEADER true)

-- 2. Acts referenced by at least one decision (nodes)
--
-- Abbreviations come from law_abbrevs, the curated table the citation resolver
-- itself uses - NOT from laws.lyhend. Riigi Teataja populates lyhend for only a
-- few hundred of 117k acts and some of those are wrong: laws.lyhend='KarS'
-- points at a 1990s ministry funding decree, and the real Karistusseadustik has
-- no lyhend at all. Publishing that column would have shipped a false mapping.
\copy (SELECT l.grupp_id AS act_id, (SELECT string_agg(DISTINCT a.abbrev, '|' ORDER BY a.abbrev) FROM law_abbrevs a WHERE a.grupp_id = l.grupp_id) AS abbrevs, l.pealkiri_et AS title_et, l.akt_liik AS act_type, l.is_in_force::text AS is_in_force FROM laws l WHERE EXISTS (SELECT 1 FROM ruling_law_citations c WHERE c.grupp_id = l.grupp_id) ORDER BY l.grupp_id) TO PROGRAM 'gzip > /tmp/cite/acts.csv.gz' WITH (FORMAT csv, HEADER true)

-- 3. Decision -> statutory provision (the main edge table)
\copy (SELECT c.ruling_id, c.grupp_id AS act_id, c.abbrev AS act_abbrev_as_cited, c.paragrahv AS paragraph, c.lg AS subsection FROM ruling_law_citations c ORDER BY c.ruling_id, c.grupp_id, c.paragrahv) TO PROGRAM 'gzip > /tmp/cite/ruling_law_citations.csv.gz' WITH (FORMAT csv, HEADER true)

-- 4. Decision -> earlier case (precedent edges)
\copy (SELECT r.from_ruling_id, r.case_root AS cited_case_root FROM ruling_citations r ORDER BY r.from_ruling_id, r.case_root) TO PROGRAM 'gzip > /tmp/cite/ruling_citations.csv.gz' WITH (FORMAT csv, HEADER true)

-- 5. Decision -> EU instrument
\copy (SELECT e.from_id AS ruling_id, e.celex FROM eu_citations e WHERE e.from_kind = 'ee_ruling' ORDER BY e.from_id, e.celex) TO PROGRAM 'gzip > /tmp/cite/eu_citations.csv.gz' WITH (FORMAT csv, HEADER true)
