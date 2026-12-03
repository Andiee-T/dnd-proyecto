-- =====================================================================
--  04_views.sql  ->  Vistas listas para exponer como métricas
--  (la API puede leerlas y publicarlas como Gauges en /actuator/prometheus)
-- =====================================================================

-- Clase principal de cada personaje (atajo usado en varias vistas)
CREATE VIEW v_character_main AS
SELECT ch.id AS character_id, ch.name AS character_name, ch.player_id, ch.level, ch.is_alive,
       r.name  AS race, COALESCE(pr.name, r.name) AS base_race,
       c.name  AS class, sc.name AS subclass, b.name AS background
FROM character ch
JOIN race r               ON r.id = ch.race_id
LEFT JOIN race pr         ON pr.id = r.parent_id
JOIN character_class cc   ON cc.character_id = ch.id AND cc.is_primary
JOIN class c              ON c.id = cc.class_id
LEFT JOIN subclass sc     ON sc.id = cc.subclass_id
JOIN background b         ON b.id = ch.background_id;

-- Clases más jugadas
CREATE VIEW v_class_popularity AS
SELECT class, count(*) AS characters,
       round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS pct
FROM v_character_main GROUP BY class ORDER BY characters DESC;

-- Razas más jugadas (subraza y raza base)
CREATE VIEW v_race_popularity AS
SELECT base_race, race, count(*) AS characters,
       round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS pct
FROM v_character_main GROUP BY base_race, race ORDER BY characters DESC;

-- Combinaciones raza / clase más numerosas
CREATE VIEW v_race_class_combos AS
SELECT race, class, count(*) AS characters,
       rank() OVER (ORDER BY count(*) DESC) AS ranking
FROM v_character_main GROUP BY race, class ORDER BY characters DESC;

-- Subclases más elegidas
CREATE VIEW v_subclass_popularity AS
SELECT c.name AS class, s.name AS subclass, count(*) AS characters,
       rank() OVER (PARTITION BY c.name ORDER BY count(*) DESC) AS rank_in_class
FROM character_class cc JOIN class c ON c.id = cc.class_id JOIN subclass s ON s.id = cc.subclass_id
GROUP BY c.name, s.name ORDER BY characters DESC;

-- Multiclases más comunes
CREATE VIEW v_multiclass_combos AS
SELECT p.name AS primary_class, s.name AS secondary_class, count(*) AS characters
FROM character_class a JOIN class p ON p.id = a.class_id AND a.is_primary
JOIN character_class b ON b.character_id = a.character_id AND NOT b.is_primary
JOIN class s ON s.id = b.class_id
GROUP BY p.name, s.name ORDER BY characters DESC;

-- Hechizos más ELEGIDOS (conocidos/preparados)
CREATE VIEW v_spells_chosen AS
SELECT s.name AS spell, s.level, ms.name AS school, count(*) AS times_chosen
FROM character_spell cs JOIN spell s ON s.id = cs.spell_id JOIN magic_school ms ON ms.id = s.school_id
GROUP BY s.name, s.level, ms.name ORDER BY times_chosen DESC;

-- Hechizos más LANZADOS en partida
CREATE VIEW v_spells_cast AS
SELECT s.name AS spell, s.level, count(*) AS casts,
       count(DISTINCT sc.character_id) AS distinct_casters,
       round(avg(sc.slot_level), 2) AS avg_slot,
       count(*) FILTER (WHERE sc.slot_level > s.level) AS upcasts
FROM spell_cast sc JOIN spell s ON s.id = sc.spell_id
GROUP BY s.name, s.level ORDER BY casts DESC;

-- Escuelas de magia por uso
CREATE VIEW v_school_usage AS
SELECT ms.name AS school, count(*) AS casts
FROM spell_cast sc JOIN spell s ON s.id = sc.spell_id JOIN magic_school ms ON ms.id = s.school_id
GROUP BY ms.name ORDER BY casts DESC;

-- Personajes más usados (sesiones jugadas)
CREATE VIEW v_most_played_characters AS
SELECT m.character_id, m.character_name, p.username, m.race, m.class, m.level,
       count(a.session_id) AS sessions_played,
       (SELECT count(*) FROM spell_cast sc WHERE sc.character_id = m.character_id) AS spells_cast
FROM v_character_main m
JOIN player p ON p.id = m.player_id
JOIN session_attendance a ON a.character_id = m.character_id
GROUP BY m.character_id, m.character_name, p.username, m.race, m.class, m.level
ORDER BY sessions_played DESC;

-- Dotes más elegidas
CREATE VIEW v_feat_popularity AS
SELECT f.name AS feat, count(*) AS characters
FROM character_feat cf JOIN feat f ON f.id = cf.feat_id
GROUP BY f.name ORDER BY characters DESC;

-- Objetos mágicos más repartidos
CREATE VIEW v_magic_item_popularity AS
SELECT i.name AS item, i.rarity, count(*) AS owners
FROM character_item ci JOIN item i ON i.id = ci.item_id
WHERE i.rarity <> 'mundane'
GROUP BY i.name, i.rarity ORDER BY owners DESC;

-- Críticos y pifias por jugador ("dados malditos")
CREATE VIEW v_player_luck AS
SELECT p.username, count(*) AS rolls,
       count(*) FILTER (WHERE d.natural_roll = 20) AS nat20,
       count(*) FILTER (WHERE d.natural_roll = 1)  AS nat1,
       round(avg(d.natural_roll), 2) AS avg_d20
FROM dice_roll d JOIN character ch ON ch.id = d.character_id JOIN player p ON p.id = ch.player_id
GROUP BY p.username ORDER BY avg_d20 DESC;

-- Distribución de tiradas d20 (perfecta para un Histogram)
CREATE VIEW v_d20_distribution AS
SELECT natural_roll, count(*) AS times FROM dice_roll GROUP BY natural_roll ORDER BY natural_roll;

-- Monstruos más derrotados
CREATE VIEW v_monster_kills AS
SELECT m.name AS monster, m.challenge_rating, sum(em.defeated) AS defeated, count(*) AS encounters
FROM encounter_monster em JOIN monster m ON m.id = em.monster_id
GROUP BY m.name, m.challenge_rating ORDER BY defeated DESC;

-- Muertes por clase (¿qué clase es más frágil?)
CREATE VIEW v_deaths_by_class AS
SELECT class, count(*) FILTER (WHERE NOT is_alive) AS deaths, count(*) AS total,
       round(100.0 * count(*) FILTER (WHERE NOT is_alive) / count(*), 2) AS death_rate_pct
FROM v_character_main GROUP BY class ORDER BY death_rate_pct DESC;

-- Actividad por campaña
CREATE VIEW v_campaign_activity AS
SELECT ca.id, ca.name, ca.setting, ca.status, dm.username AS dm,
       count(DISTINCT gs.id) AS sessions,
       round(avg(gs.duration_min)) AS avg_minutes,
       count(DISTINCT a.character_id) AS characters,
       max(gs.played_at) AS last_session
FROM campaign ca JOIN player dm ON dm.id = ca.dm_id
LEFT JOIN game_session gs ON gs.campaign_id = ca.id
LEFT JOIN session_attendance a ON a.session_id = gs.id
GROUP BY ca.id, ca.name, ca.setting, ca.status, dm.username
ORDER BY sessions DESC;

-- Resumen general (una fila; útil para un endpoint /stats)
CREATE VIEW v_summary AS
SELECT (SELECT count(*) FROM player)              AS players,
       (SELECT count(*) FROM campaign)            AS campaigns,
       (SELECT count(*) FROM campaign WHERE status = 'active') AS active_campaigns,
       (SELECT count(*) FROM character)           AS characters,
       (SELECT count(*) FROM character WHERE NOT is_alive) AS dead_characters,
       (SELECT count(*) FROM game_session)        AS sessions,
       (SELECT count(*) FROM spell_cast)          AS spell_casts,
       (SELECT count(*) FROM dice_roll)           AS dice_rolls;
