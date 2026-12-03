-- =====================================================================
--  03_seed_data.sql  ->  Genera datos de ACTIVIDAD masivos y realistas
--
--  No es aleatorio "plano": usa pesos de popularidad para que las métricas
--  tengan picos claros (p.ej. Variant Human + Fighter, Tiefling + Warlock,
--  Fireball, Healing Word, Eldritch Blast...).
--  Semilla fija -> siempre genera los MISMOS datos (reproducible).
--
--  Truco usado para elegir con pesos:  ORDER BY -ln(random()) / peso LIMIT 1
-- =====================================================================
SELECT setseed(0.42);

-- ---------------------------------------------------------------------
-- 1. Tablas temporales de pesos (sólo existen durante este script)
-- ---------------------------------------------------------------------
CREATE TEMP TABLE w_class(name TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_class VALUES
 ('Fighter',14),('Rogue',12),('Wizard',11),('Cleric',11),('Paladin',10),('Warlock',10),
 ('Ranger',8),('Bard',8),('Sorcerer',8),('Barbarian',8),('Druid',7),('Monk',6),('Artificer',3);

CREATE TEMP TABLE w_race(name TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_race VALUES
 ('Human (Variant)',14),('Human (Standard)',5),('Hill Dwarf',3),('Mountain Dwarf',4),('Duergar',1),
 ('High Elf',5),('Wood Elf',5),('Drow',3),('Eladrin',1.5),('Lightfoot Halfling',3.5),('Stout Halfling',2),
 ('Rock Gnome',2),('Forest Gnome',1.5),('Deep Gnome',0.8),('Dragonborn',6),('Half-Elf',9),('Half-Orc',5),
 ('Tiefling',8),('Aasimar',4),('Goliath',3),('Tabaxi',3),('Firbolg',2.5),('Kenku',1),('Lizardfolk',1),
 ('Tortle',1.5),('Air Genasi',0.7),('Earth Genasi',0.7),('Fire Genasi',0.7),('Water Genasi',0.7),
 ('Goblin',1.5),('Kobold',1),('Orc',1.5),('Warforged',2),('Changeling',1.5),('Triton',1);

-- Afinidad raza/clase: multiplica el peso de la raza según la clase elegida
CREATE TEMP TABLE w_affinity(race TEXT, class TEXT, mult NUMERIC, PRIMARY KEY(race,class));
INSERT INTO w_affinity VALUES
 ('High Elf','Wizard',3.5),('Wood Elf','Ranger',3.5),('Wood Elf','Druid',2),('Wood Elf','Monk',2),
 ('Drow','Warlock',2),('Drow','Rogue',2.5),('Lightfoot Halfling','Rogue',3.5),('Lightfoot Halfling','Bard',2),
 ('Stout Halfling','Rogue',2),('Rock Gnome','Artificer',4),('Rock Gnome','Wizard',2.5),('Forest Gnome','Wizard',2),
 ('Dragonborn','Paladin',3),('Dragonborn','Sorcerer',2.5),('Half-Elf','Bard',3),('Half-Elf','Warlock',2.5),
 ('Half-Elf','Sorcerer',2),('Half-Orc','Barbarian',3.5),('Half-Orc','Fighter',2),('Tiefling','Warlock',3.5),
 ('Tiefling','Sorcerer',2.5),('Tiefling','Bard',2),('Aasimar','Paladin',3),('Aasimar','Cleric',2.5),
 ('Goliath','Barbarian',3.5),('Goliath','Fighter',2),('Tabaxi','Rogue',3),('Tabaxi','Monk',2.5),
 ('Firbolg','Druid',3.5),('Firbolg','Cleric',2),('Kenku','Rogue',2.5),('Lizardfolk','Druid',2),
 ('Tortle','Monk',2),('Tortle','Druid',2),('Fire Genasi','Wizard',2),('Water Genasi','Druid',2),
 ('Earth Genasi','Fighter',2),('Air Genasi','Monk',2),('Goblin','Rogue',3),('Kobold','Sorcerer',2),
 ('Orc','Barbarian',3),('Warforged','Fighter',2.5),('Warforged','Artificer',2.5),('Changeling','Bard',3),
 ('Triton','Paladin',2),('Mountain Dwarf','Fighter',2.5),('Mountain Dwarf','Paladin',1.5),
 ('Hill Dwarf','Cleric',3.5),('Duergar','Fighter',2),('Eladrin','Warlock',2),('Deep Gnome','Rogue',2),
 ('Human (Variant)','Fighter',1.5),('Human (Variant)','Paladin',1.3),
 ('Half-Orc','Wizard',0.3),('Goliath','Wizard',0.3),('Kobold','Barbarian',0.4),('Lightfoot Halfling','Barbarian',0.4);

-- Combinaciones típicas de multiclase
CREATE TEMP TABLE w_multiclass(primary_class TEXT, secondary TEXT, w NUMERIC);
INSERT INTO w_multiclass VALUES
 ('Paladin','Warlock',6),('Sorcerer','Warlock',6),('Bard','Warlock',4),('Warlock','Sorcerer',3),
 ('Fighter','Rogue',3),('Fighter','Wizard',2),('Rogue','Fighter',3),('Ranger','Rogue',3),
 ('Barbarian','Fighter',3),('Cleric','Fighter',2),('Druid','Cleric',1.5),('Wizard','Fighter',1.5),
 ('Monk','Rogue',2),('Paladin','Sorcerer',3),('Fighter','Cleric',1.5),('Rogue','Warlock',2),
 ('Artificer','Wizard',1.5),('Barbarian','Druid',1.5),('Ranger','Druid',1.5),('Cleric','Wizard',1);

CREATE TEMP TABLE w_subclass(name TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_subclass VALUES
 ('Battle Master',3),('Echo Knight',1.5),('Rune Knight',1.5),('Champion',1.5),('Eldritch Knight',1.5),
 ('Gloom Stalker',3),('Hunter',1.5),('Circle of the Moon',2.5),('Circle of the Shepherd',1.5),('Circle of Stars',2),
 ('Twilight Domain',2.5),('Life Domain',2),('Light Domain',1.5),('Peace Domain',1.5),('War Domain',1.2),
 ('The Hexblade',3),('The Fiend',2),('The Great Old One',1.5),('Divine Soul',2.5),('Draconic Bloodline',2),
 ('Clockwork Soul',1.5),('Aberrant Mind',1.5),('Wild Magic',1.5),('School of Evocation',2),('Bladesinging',2),
 ('School of Divination',2),('Chronurgy Magic',1.3),('Oath of Vengeance',2),('Oath of Devotion',2),
 ('Oath of Conquest',1.3),('Assassin',2),('Arcane Trickster',2),('Swashbuckler',1.5),('Soulknife',1.5),
 ('College of Eloquence',2),('College of Lore',2),('College of Swords',1.3),('Path of the Totem Warrior',2.5),
 ('Path of the Zealot',2),('Path of the Berserker',1.2),('Path of the Ancestral Guardian',1.3),
 ('Way of Shadow',2),('Way of the Open Hand',1.5),('Way of Mercy',1.3),('Way of the Kensei',1.2),
 ('Artillerist',1.5),('Armorer',1.5),('Battle Smith',1.5),('Oathbreaker',0.5),('Path of the Beast',1.2);

CREATE TEMP TABLE w_background(name TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_background VALUES
 ('Acolyte',2),('Criminal',2),('Folk Hero',2),('Sage',2.5),('Soldier',2.5),('Outlander',2),('Noble',1.5),
 ('Urchin',1.5),('Hermit',1.2),('Entertainer',1.3),('Charlatan',1.5),('Haunted One',0.8);

CREATE TEMP TABLE w_alignment(code TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_alignment VALUES ('CG',20),('NG',18),('CN',15),('LG',10),('TN',10),('LN',7),('NE',6),('CE',3),('LE',3);

CREATE TEMP TABLE w_spell(name TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_spell VALUES
 ('Eldritch Blast',15),('Fire Bolt',8),('Guidance',8),('Toll the Dead',6),('Mage Hand',6),('Minor Illusion',5),
 ('Vicious Mockery',6),('Sacred Flame',5),('Prestidigitation',4),('Booming Blade',4),('Mind Sliver',4),('Shillelagh',4),
 ('Healing Word',12),('Shield',12),('Bless',7),('Hunter''s Mark',8),('Hex',8),('Magic Missile',5),('Cure Wounds',5),
 ('Sleep',4),('Absorb Elements',5),('Faerie Fire',4),('Guiding Bolt',5),('Find Familiar',5),('Silvery Barbs',1),
 ('Misty Step',12),('Spiritual Weapon',9),('Hold Person',6),('Web',6),('Shatter',4),('Pass without Trace',5),
 ('Invisibility',4),('Moonbeam',4),('Scorching Ray',4),('Spike Growth',4),('Lesser Restoration',3),
 ('Fireball',18),('Counterspell',12),('Spirit Guardians',9),('Hypnotic Pattern',7),('Haste',6),('Revivify',7),
 ('Conjure Animals',4),('Fly',4),('Lightning Bolt',3),('Hunger of Hadar',3),('Dispel Magic',4),
 ('Polymorph',7),('Banishment',6),('Greater Invisibility',4),('Dimension Door',4),('Wall of Fire',3),
 ('Animate Objects',4),('Wall of Force',5),('Hold Monster',4),('Synaptic Static',4),('Greater Restoration',3),
 ('Disintegrate',4),('Heal',4),('Mass Suggestion',3),('Forcecage',4),('Plane Shift',3),('Teleport',3),
 ('Simulacrum',1),('Power Word Stun',3),('Feeblemind',3),('Wish',6),('Meteor Swarm',4),('True Polymorph',4);

CREATE TEMP TABLE w_feat(name TEXT PRIMARY KEY, w NUMERIC);
INSERT INTO w_feat VALUES
 ('Great Weapon Master',6),('Sharpshooter',6),('Polearm Master',5),('Sentinel',4),('War Caster',6),('Lucky',6),
 ('Resilient',6),('Fey Touched',5),('Alert',4),('Crossbow Expert',4),('Tough',3),('Mobile',3),('Shadow Touched',2.5),
 ('Telekinetic',3),('Inspiring Leader',2.5),('Magic Initiate',3),('Skill Expert',3),('Spell Sniper',2),
 ('Elemental Adept',2),('Mage Slayer',1.5),('Shield Master',2),('Healer',1.5),('Metamagic Adept',2),
 ('Eldritch Adept',1.5),('Fighting Initiate',2);

CREATE TEMP TABLE w_feat_class(feat TEXT, class TEXT, mult NUMERIC);
INSERT INTO w_feat_class VALUES
 ('Great Weapon Master','Barbarian',3),('Great Weapon Master','Fighter',2),('Great Weapon Master','Paladin',2),
 ('Sharpshooter','Ranger',3),('Sharpshooter','Fighter',2),('Sharpshooter','Rogue',1.5),
 ('Crossbow Expert','Rogue',2),('Crossbow Expert','Fighter',1.5),('Polearm Master','Fighter',2),('Polearm Master','Paladin',2),
 ('War Caster','Cleric',3),('War Caster','Druid',3),('War Caster','Wizard',2),('War Caster','Sorcerer',2),
 ('War Caster','Warlock',2.5),('War Caster','Paladin',1.5),('Resilient','Wizard',2),('Resilient','Sorcerer',1.5),
 ('Fey Touched','Wizard',2),('Fey Touched','Sorcerer',2),('Fey Touched','Warlock',2),('Telekinetic','Cleric',1.5),
 ('Sentinel','Fighter',2),('Sentinel','Paladin',1.5),('Sentinel','Barbarian',1.5),('Elemental Adept','Sorcerer',2),
 ('Spell Sniper','Warlock',2.5),('Mobile','Monk',3),('Inspiring Leader','Bard',2),('Inspiring Leader','Paladin',2),
 ('War Caster','Fighter',0.2),('War Caster','Barbarian',0.1),('War Caster','Rogue',0.2),('War Caster','Monk',0.1),
 ('Great Weapon Master','Wizard',0.05),('Great Weapon Master','Sorcerer',0.05),('Great Weapon Master','Rogue',0.1),
 ('Great Weapon Master','Monk',0.05),('Metamagic Adept','Fighter',0.1),('Metamagic Adept','Barbarian',0.05),
 ('Polearm Master','Wizard',0.05),('Sharpshooter','Wizard',0.05),('Sharpshooter','Cleric',0.1);

-- Equipo inicial por clase (varias variantes)
CREATE TEMP TABLE kit(class TEXT, variant INT, item TEXT, qty INT, equipped BOOLEAN);
INSERT INTO kit VALUES
 ('Barbarian',1,'Greataxe',1,TRUE),('Barbarian',1,'Handaxe',2,FALSE),('Barbarian',1,'Javelin',4,FALSE),('Barbarian',1,'Explorer''s Pack',1,FALSE),
 ('Barbarian',2,'Greatsword',1,TRUE),('Barbarian',2,'Javelin',4,FALSE),('Barbarian',2,'Explorer''s Pack',1,FALSE),
 ('Bard',1,'Rapier',1,TRUE),('Bard',1,'Leather Armor',1,TRUE),('Bard',1,'Lute',1,FALSE),('Bard',1,'Dagger',1,FALSE),('Bard',1,'Entertainer''s Pack',1,FALSE),
 ('Bard',2,'Longsword',1,TRUE),('Bard',2,'Leather Armor',1,TRUE),('Bard',2,'Lute',1,FALSE),('Bard',2,'Diplomat''s Pack',1,FALSE),
 ('Cleric',1,'Mace',1,TRUE),('Cleric',1,'Scale Mail',1,TRUE),('Cleric',1,'Shield',1,TRUE),('Cleric',1,'Holy Symbol (Amulet)',1,TRUE),('Cleric',1,'Priest''s Pack',1,FALSE),('Cleric',1,'Light Crossbow',1,FALSE),
 ('Cleric',2,'Warhammer',1,TRUE),('Cleric',2,'Chain Mail',1,TRUE),('Cleric',2,'Shield',1,TRUE),('Cleric',2,'Holy Symbol (Amulet)',1,TRUE),('Cleric',2,'Explorer''s Pack',1,FALSE),
 ('Druid',1,'Scimitar',1,TRUE),('Druid',1,'Leather Armor',1,TRUE),('Druid',1,'Druidic Focus (Sprig of Mistletoe)',1,TRUE),('Druid',1,'Explorer''s Pack',1,FALSE),('Druid',1,'Herbalism Kit',1,FALSE),
 ('Druid',2,'Quarterstaff',1,TRUE),('Druid',2,'Hide Armor',1,TRUE),('Druid',2,'Shield',1,TRUE),('Druid',2,'Explorer''s Pack',1,FALSE),
 ('Fighter',1,'Longsword',1,TRUE),('Fighter',1,'Chain Mail',1,TRUE),('Fighter',1,'Shield',1,TRUE),('Fighter',1,'Light Crossbow',1,FALSE),('Fighter',1,'Crossbow Bolts (20)',1,FALSE),('Fighter',1,'Dungeoneer''s Pack',1,FALSE),
 ('Fighter',2,'Greatsword',1,TRUE),('Fighter',2,'Chain Mail',1,TRUE),('Fighter',2,'Handaxe',2,FALSE),('Fighter',2,'Explorer''s Pack',1,FALSE),
 ('Fighter',3,'Longbow',1,TRUE),('Fighter',3,'Arrows (20)',2,FALSE),('Fighter',3,'Leather Armor',1,TRUE),('Fighter',3,'Shortsword',2,TRUE),('Fighter',3,'Explorer''s Pack',1,FALSE),
 ('Fighter',4,'Halberd',1,TRUE),('Fighter',4,'Chain Mail',1,TRUE),('Fighter',4,'Light Crossbow',1,FALSE),('Fighter',4,'Dungeoneer''s Pack',1,FALSE),
 ('Monk',1,'Shortsword',1,TRUE),('Monk',1,'Dart',10,FALSE),('Monk',1,'Explorer''s Pack',1,FALSE),
 ('Monk',2,'Quarterstaff',1,TRUE),('Monk',2,'Dart',10,FALSE),('Monk',2,'Dungeoneer''s Pack',1,FALSE),
 ('Paladin',1,'Longsword',1,TRUE),('Paladin',1,'Shield',1,TRUE),('Paladin',1,'Chain Mail',1,TRUE),('Paladin',1,'Javelin',5,FALSE),('Paladin',1,'Holy Symbol (Amulet)',1,TRUE),('Paladin',1,'Priest''s Pack',1,FALSE),
 ('Paladin',2,'Greatsword',1,TRUE),('Paladin',2,'Chain Mail',1,TRUE),('Paladin',2,'Javelin',5,FALSE),('Paladin',2,'Explorer''s Pack',1,FALSE),
 ('Ranger',1,'Longbow',1,TRUE),('Ranger',1,'Arrows (20)',2,FALSE),('Ranger',1,'Leather Armor',1,TRUE),('Ranger',1,'Shortsword',2,TRUE),('Ranger',1,'Explorer''s Pack',1,FALSE),
 ('Ranger',2,'Longbow',1,TRUE),('Ranger',2,'Arrows (20)',2,FALSE),('Ranger',2,'Scale Mail',1,TRUE),('Ranger',2,'Scimitar',2,TRUE),('Ranger',2,'Dungeoneer''s Pack',1,FALSE),
 ('Rogue',1,'Rapier',1,TRUE),('Rogue',1,'Shortbow',1,FALSE),('Rogue',1,'Arrows (20)',1,FALSE),('Rogue',1,'Leather Armor',1,TRUE),('Rogue',1,'Dagger',2,FALSE),('Rogue',1,'Thieves'' Tools',1,FALSE),('Rogue',1,'Burglar''s Pack',1,FALSE),
 ('Rogue',2,'Shortsword',2,TRUE),('Rogue',2,'Hand Crossbow',1,FALSE),('Rogue',2,'Leather Armor',1,TRUE),('Rogue',2,'Thieves'' Tools',1,FALSE),('Rogue',2,'Dungeoneer''s Pack',1,FALSE),
 ('Sorcerer',1,'Light Crossbow',1,FALSE),('Sorcerer',1,'Crossbow Bolts (20)',1,FALSE),('Sorcerer',1,'Arcane Focus (Crystal)',1,TRUE),('Sorcerer',1,'Dagger',2,FALSE),('Sorcerer',1,'Dungeoneer''s Pack',1,FALSE),
 ('Sorcerer',2,'Quarterstaff',1,TRUE),('Sorcerer',2,'Component Pouch',1,TRUE),('Sorcerer',2,'Explorer''s Pack',1,FALSE),
 ('Warlock',1,'Light Crossbow',1,FALSE),('Warlock',1,'Crossbow Bolts (20)',1,FALSE),('Warlock',1,'Arcane Focus (Crystal)',1,TRUE),('Warlock',1,'Leather Armor',1,TRUE),('Warlock',1,'Dagger',2,FALSE),('Warlock',1,'Scholar''s Pack',1,FALSE),
 ('Warlock',2,'Longsword',1,TRUE),('Warlock',2,'Leather Armor',1,TRUE),('Warlock',2,'Component Pouch',1,TRUE),('Warlock',2,'Dungeoneer''s Pack',1,FALSE),
 ('Wizard',1,'Quarterstaff',1,TRUE),('Wizard',1,'Arcane Focus (Crystal)',1,TRUE),('Wizard',1,'Spellbook',1,FALSE),('Wizard',1,'Scholar''s Pack',1,FALSE),
 ('Wizard',2,'Dagger',1,TRUE),('Wizard',2,'Component Pouch',1,TRUE),('Wizard',2,'Spellbook',1,FALSE),('Wizard',2,'Explorer''s Pack',1,FALSE),
 ('Artificer',1,'Light Crossbow',1,TRUE),('Artificer',1,'Crossbow Bolts (20)',1,FALSE),('Artificer',1,'Studded Leather Armor',1,TRUE),('Artificer',1,'Thieves'' Tools',1,FALSE),('Artificer',1,'Tinker''s Tools',1,FALSE),('Artificer',1,'Dungeoneer''s Pack',1,FALSE),
 ('Artificer',2,'Warhammer',1,TRUE),('Artificer',2,'Scale Mail',1,TRUE),('Artificer',2,'Shield',1,TRUE),('Artificer',2,'Tinker''s Tools',1,FALSE);

-- Para el resto de tablas con peso por defecto 1
CREATE TEMP TABLE name_first(n TEXT);
INSERT INTO name_first SELECT unnest(ARRAY[
 'Aelar','Thorin','Lyra','Kael','Mira','Brann','Seraphine','Doran','Elowen','Garrick','Isolde','Jaren','Kira',
 'Lorien','Maelis','Nyx','Orin','Pella','Quill','Rowan','Sylas','Talia','Ulric','Vex','Wren','Xander','Yara',
 'Zephyr','Arwyn','Bryn','Cassian','Dahlia','Eamon','Fenris','Gwyn','Hollis','Ilyra','Jorah','Kestrel','Liora',
 'Magnus','Nerys','Oberon','Priya','Riven','Sable','Theron','Ursa','Vesper','Willow','Ash','Bram','Corvin',
 'Delphine','Ember','Faelan','Grimm','Hesper','Ivo','Juno','Korrin','Lucan','Morrigan','Nim','Osric','Perrin',
 'Ronan','Saoirse','Tamsin','Vaelin','Zara','Alma','Bruno','Carmen','Dario','Elena','Fausto','Ginebra','Hugo','Iker']);
CREATE TEMP TABLE name_last(n TEXT);
INSERT INTO name_last SELECT unnest(ARRAY[
 'Ironfist','Brightwood','Stormborn','Ashvale','Nightshade','Emberforge','Silverleaf','Thornheart','Ravencrest',
 'Duskwalker','Oakenshield','Frostmantle','Goldmane','Blackbriar','Swiftwind','Moonwhisper','Stonehelm',
 'Grimsbane','Highcliff','Wildmere','Starfall','Deepdelver','Underbough','Firebrand','Shadowmere','Sunsorrow',
 'Hollowell','Ironhide','Copperkettle','Greycloak','Mistvale','Redmoor','Wintermark','Vantorr','Kellwood',
 'Darkwater','Lightbringer','Bonecrusher','Quickfoot','Fairweather','del Valle','de la Torre','Montenegro']);

-- ---------------------------------------------------------------------
-- 2. Función que crea UN personaje completo y coherente
-- ---------------------------------------------------------------------
CREATE FUNCTION pg_temp.make_character(p_player INT, p_campaign INT, p_level INT, p_created TIMESTAMPTZ)
RETURNS INT LANGUAGE plpgsql AS $$
DECLARE
  v_id INT; v_class INT; v_class_name TEXT; v_race INT; v_race_name TEXT;
  v_sec INT := NULL; v_sec_levels INT := 0; v_prim_levels INT;
  v_scores INT[]; v_order INT[]; v_final INT[] := ARRAY[0,0,0,0,0,0];
  v_tmp INT; i INT; v_asi INT; v_feats INT := 0; v_feat INT;
  v_hp INT; v_con_mod INT; r RECORD; v_known INT; v_cantrips INT; v_max INT; v_variant INT;
  v_prim_ab INT; v_spell_ab INT; v_magic INT; v_rarities item_rarity[];
BEGIN
  -- Clase principal
  SELECT c.id, c.name, c.primary_ability_id, c.spell_ability_id
    INTO v_class, v_class_name, v_prim_ab, v_spell_ab
    FROM class c JOIN w_class w ON w.name = c.name
    ORDER BY -ln(random()) / w.w LIMIT 1;

  -- Raza (peso base * afinidad con la clase)
  SELECT ra.id, ra.name INTO v_race, v_race_name
    FROM race ra JOIN w_race w ON w.name = ra.name
    LEFT JOIN w_affinity a ON a.race = ra.name AND a.class = v_class_name
    ORDER BY -ln(random()) / (w.w * COALESCE(a.mult,1)) LIMIT 1;

  -- Multiclase (14% a partir de nivel 4)
  IF p_level >= 4 AND random() < 0.14 THEN
    SELECT c.id INTO v_sec FROM class c
      LEFT JOIN w_multiclass m ON m.primary_class = v_class_name AND m.secondary = c.name
      WHERE c.id <> v_class
      ORDER BY -ln(random()) / COALESCE(m.w, 0.3) LIMIT 1;
    v_sec_levels := 1 + floor(random() * LEAST(p_level / 2, 6))::INT;
  END IF;
  v_prim_levels := p_level - v_sec_levels;

  INSERT INTO character(player_id, campaign_id, name, race_id, background_id, alignment_id, level,
                        max_hp, strength, dexterity, constitution, intelligence, wisdom, charisma, gold, created_at)
  VALUES (p_player, p_campaign,
          (SELECT n FROM name_first ORDER BY random() LIMIT 1) || ' ' || (SELECT n FROM name_last ORDER BY random() LIMIT 1),
          v_race,
          (SELECT b.id FROM background b LEFT JOIN w_background w ON w.name=b.name ORDER BY -ln(random())/COALESCE(w.w,1) LIMIT 1),
          (SELECT a.id FROM alignment a JOIN w_alignment w ON w.code=a.code ORDER BY -ln(random())/w.w LIMIT 1),
          p_level, 1, 10,10,10,10,10,10,
          round((10 + random() * 40 * p_level * p_level)::NUMERIC, 2),
          p_created)
  RETURNING id INTO v_id;

  -- Clases + subclases
  INSERT INTO character_class(character_id, class_id, subclass_id, levels, is_primary)
  SELECT v_id, c.id,
         CASE WHEN lv >= c.subclass_level THEN
           (SELECT s.id FROM subclass s LEFT JOIN w_subclass w ON w.name=s.name
             WHERE s.class_id=c.id ORDER BY -ln(random())/COALESCE(w.w,1) LIMIT 1) END,
         lv, c.id = v_class
  FROM (VALUES (v_class, v_prim_levels), (v_sec, v_sec_levels)) x(cid, lv)
  JOIN class c ON c.id = x.cid
  WHERE x.cid IS NOT NULL;

  -- Puntuaciones: 4d6 quitando el menor, ordenadas de mayor a menor
  SELECT array_agg(s ORDER BY s DESC) INTO v_scores FROM (
    SELECT (SELECT sum(d) - min(d) FROM (SELECT 1 + floor(random()*6)::INT d FROM generate_series(1,4) WHERE g > 0) z) s
    FROM generate_series(1,6) g) t;
  -- Orden de prioridad: principal, aptitud mágica, CON, resto al azar
  v_order := ARRAY[v_prim_ab];
  IF v_spell_ab IS NOT NULL AND v_spell_ab <> v_prim_ab THEN v_order := v_order || v_spell_ab; END IF;
  IF NOT (3 = ANY(v_order)) THEN v_order := v_order || 3; END IF;
  SELECT v_order || array_agg(a ORDER BY random()) INTO v_order
    FROM generate_series(1,6) a WHERE NOT (a = ANY(v_order));
  FOR i IN 1..6 LOOP v_final[v_order[i]] := v_scores[i]; END LOOP;

  -- Bonos raciales (subraza + raza padre)
  FOR r IN SELECT rab.ability_id, rab.bonus FROM race_ability_bonus rab
           WHERE rab.race_id IN (SELECT id FROM race WHERE id = v_race UNION SELECT parent_id FROM race WHERE id = v_race)
  LOOP v_final[r.ability_id] := v_final[r.ability_id] + r.bonus; END LOOP;
  IF v_race_name IN ('Half-Elf','Warforged') THEN   -- +1 a dos elegibles
    v_final[v_order[2]] := v_final[v_order[2]] + 1; v_final[3] := v_final[3] + 1;
  END IF;

  -- Mejoras de característica / dotes
  v_asi := (SELECT count(*) FROM unnest(ARRAY[4,8,12,16,19]) l WHERE l <= v_prim_levels)
         + CASE WHEN v_class_name='Fighter' THEN (SELECT count(*) FROM unnest(ARRAY[6,14]) l WHERE l <= v_prim_levels) ELSE 0 END
         + CASE WHEN v_class_name='Rogue' AND v_prim_levels >= 10 THEN 1 ELSE 0 END;
  IF v_race_name = 'Human (Variant)' THEN
    SELECT f.id INTO v_feat FROM feat f LEFT JOIN w_feat w ON w.name=f.name
      LEFT JOIN w_feat_class fc ON fc.feat=f.name AND fc.class=v_class_name
      ORDER BY -ln(random())/(COALESCE(w.w,1)*COALESCE(fc.mult,1)) LIMIT 1;
    INSERT INTO character_feat VALUES (v_id, v_feat, 1);
    v_final[v_order[1]] := v_final[v_order[1]] + 1;
  END IF;
  FOR i IN 1..v_asi LOOP
    IF random() < 0.35 OR v_final[v_order[1]] >= 20 AND random() < 0.6 THEN
      SELECT f.id INTO v_feat FROM feat f LEFT JOIN w_feat w ON w.name=f.name
        LEFT JOIN w_feat_class fc ON fc.feat=f.name AND fc.class=v_class_name
        WHERE f.id NOT IN (SELECT feat_id FROM character_feat WHERE character_id=v_id)
        ORDER BY -ln(random())/(COALESCE(w.w,1)*COALESCE(fc.mult,1)) LIMIT 1;
      INSERT INTO character_feat VALUES (v_id, v_feat, (ARRAY[4,8,12,16,19])[LEAST(i,5)]);
    ELSIF v_final[v_order[1]] <= 18 THEN
      v_final[v_order[1]] := v_final[v_order[1]] + 2;
    ELSE
      v_final[v_order[1]] := LEAST(20, v_final[v_order[1]] + 1);
      v_final[v_order[2]] := LEAST(20, v_final[v_order[2]] + 1);
    END IF;
  END LOOP;
  FOR i IN 1..6 LOOP v_final[i] := GREATEST(3, LEAST(20, v_final[i])); END LOOP;

  -- Puntos de golpe
  v_con_mod := floor((v_final[3] - 10) / 2.0);
  SELECT sum(CASE WHEN cc.is_primary THEN c.hit_die + (cc.levels-1) * (c.hit_die/2 + 1)
                  ELSE cc.levels * (c.hit_die/2 + 1) END) INTO v_hp
    FROM character_class cc JOIN class c ON c.id=cc.class_id WHERE cc.character_id=v_id;
  v_hp := v_hp + v_con_mod * p_level
        + CASE WHEN v_race_name='Hill Dwarf' THEN p_level ELSE 0 END
        + CASE WHEN EXISTS (SELECT 1 FROM character_feat cf JOIN feat f ON f.id=cf.feat_id
                            WHERE cf.character_id=v_id AND f.name='Tough') THEN 2*p_level ELSE 0 END;

  UPDATE character SET max_hp = GREATEST(v_hp, p_level),
         strength=v_final[1], dexterity=v_final[2], constitution=v_final[3],
         intelligence=v_final[4], wisdom=v_final[5], charisma=v_final[6]
   WHERE id = v_id;

  -- Habilidades: trasfondo + elecciones de clase
  INSERT INTO character_skill(character_id, skill_id)
    SELECT v_id, bs.skill_id FROM background_skill bs JOIN character ch ON ch.background_id = bs.background_id
    WHERE ch.id = v_id;
  INSERT INTO character_skill(character_id, skill_id)
    SELECT v_id, o.skill_id FROM class_skill_option o
    WHERE o.class_id = v_class AND o.skill_id NOT IN (SELECT skill_id FROM character_skill WHERE character_id=v_id)
    ORDER BY random() LIMIT (SELECT skill_choices FROM class WHERE id=v_class);
  IF v_class_name = 'Rogue' OR (v_class_name = 'Bard' AND v_prim_levels >= 3) THEN
    UPDATE character_skill SET expertise = TRUE WHERE (character_id, skill_id) IN
      (SELECT character_id, skill_id FROM character_skill WHERE character_id=v_id ORDER BY random() LIMIT 2);
  END IF;

  -- Idiomas
  INSERT INTO character_language
    SELECT DISTINCT v_id, rl.language_id FROM race_language rl
    WHERE rl.race_id IN (SELECT id FROM race WHERE id = v_race UNION SELECT parent_id FROM race WHERE id = v_race)
    ON CONFLICT DO NOTHING;
  INSERT INTO character_language
    SELECT v_id, l.id FROM language l
    WHERE l.id NOT IN (SELECT language_id FROM character_language WHERE character_id=v_id)
    ORDER BY random() LIMIT (CASE WHEN v_race_name LIKE 'Human%' OR v_race_name='Half-Elf' THEN 1 ELSE 0 END)
                           + (CASE WHEN random() < 0.4 THEN 1 ELSE 0 END)
    ON CONFLICT DO NOTHING;

  -- Equipo inicial
  SELECT variant INTO v_variant FROM (SELECT DISTINCT variant FROM kit WHERE class=v_class_name) k ORDER BY random() LIMIT 1;
  INSERT INTO character_item(character_id, item_id, quantity, equipped, acquired_at)
    SELECT v_id, it.id, k.qty, k.equipped, p_created FROM kit k JOIN item it ON it.name = k.item
    WHERE k.class = v_class_name AND k.variant = v_variant;
  IF random() < 0.7 THEN
    INSERT INTO character_item(character_id, item_id, quantity, acquired_at)
      SELECT v_id, id, 1 + floor(random()*4)::INT, p_created FROM item WHERE name='Potion of Healing';
  END IF;

  -- Objetos mágicos según nivel
  v_rarities := CASE WHEN p_level <= 4 THEN ARRAY['common','uncommon']::item_rarity[]
                     WHEN p_level <= 10 THEN ARRAY['common','uncommon','rare']::item_rarity[]
                     WHEN p_level <= 16 THEN ARRAY['uncommon','rare','very_rare']::item_rarity[]
                     ELSE ARRAY['uncommon','rare','very_rare','legendary']::item_rarity[] END;
  v_magic := floor(random() * (p_level / 2.5 + 1))::INT;
  INSERT INTO character_item(character_id, item_id, quantity, equipped, attuned, acquired_at)
    SELECT v_id, it.id, 1, TRUE, it.requires_attunement, p_created + random() * (now() - p_created)
    FROM item it
    WHERE it.rarity = ANY(v_rarities) AND it.rarity <> 'mundane'
    ORDER BY -ln(random()) / (CASE it.rarity WHEN 'common' THEN 4 WHEN 'uncommon' THEN 4 WHEN 'rare' THEN 2
                                             WHEN 'very_rare' THEN 1 ELSE 0.3 END)
    LIMIT v_magic;

  -- Hechizos por cada clase lanzadora
  FOR r IN SELECT cc.class_id, cc.levels, c.name, c.caster, s.name AS sub
           FROM character_class cc JOIN class c ON c.id=cc.class_id
           LEFT JOIN subclass s ON s.id = cc.subclass_id
           WHERE cc.character_id = v_id
  LOOP
    v_max := 0; v_known := 0; v_cantrips := 0;
    IF r.caster = 'full' THEN
      v_max := LEAST(9, ceil(r.levels / 2.0)::INT);
      v_known := LEAST(r.levels + 1 + CASE WHEN r.name='Wizard' THEN r.levels/2 ELSE 0 END, 25);
      v_cantrips := CASE WHEN r.name IN ('Sorcerer') THEN 4 WHEN r.name IN ('Cleric','Wizard') THEN 3 ELSE 2 END
                    + (r.levels >= 4)::INT + (r.levels >= 10)::INT;
    ELSIF r.caster = 'pact' THEN
      v_max := LEAST(5, ceil(r.levels / 2.0)::INT);
      v_known := LEAST(r.levels + 1, 15);
      v_cantrips := 2 + (r.levels >= 4)::INT + (r.levels >= 10)::INT;
    ELSIF r.caster = 'half' AND (r.levels >= 2 OR r.name = 'Artificer') THEN
      v_max := LEAST(5, (r.levels + 3) / 4);
      v_known := r.levels / 2 + 2;
      v_cantrips := CASE WHEN r.name='Artificer' THEN 2 + (r.levels >= 10)::INT ELSE 0 END;
    ELSIF r.sub IN ('Eldritch Knight','Arcane Trickster') AND r.levels >= 3 THEN
      v_max := CASE WHEN r.levels >= 19 THEN 4 WHEN r.levels >= 13 THEN 3 WHEN r.levels >= 7 THEN 2 ELSE 1 END;
      v_known := r.levels / 2 + 1;
      v_cantrips := 2 + (r.levels >= 10)::INT;
    END IF;
    CONTINUE WHEN v_max = 0;

    INSERT INTO character_spell(character_id, spell_id, class_id, prepared, learned_at)
    SELECT v_id, sp.id, r.class_id, CASE WHEN r.name='Wizard' THEN random() < 0.6 ELSE TRUE END,
           p_created + random() * (now() - p_created) * 0.5
    FROM spell sp
    JOIN class_spell cs ON cs.spell_id = sp.id
    JOIN class src ON src.id = cs.class_id
       AND src.name = CASE WHEN r.sub IN ('Eldritch Knight','Arcane Trickster') AND r.caster='none' THEN 'Wizard' ELSE r.name END
    LEFT JOIN w_spell w ON w.name = sp.name
    WHERE sp.level = 0 AND sp.id NOT IN (SELECT spell_id FROM character_spell WHERE character_id=v_id)
    ORDER BY -ln(random()) / COALESCE(w.w, 1) LIMIT v_cantrips;

    INSERT INTO character_spell(character_id, spell_id, class_id, prepared, learned_at)
    SELECT v_id, sp.id, r.class_id, CASE WHEN r.name='Wizard' THEN random() < 0.6 ELSE TRUE END,
           p_created + random() * (now() - p_created) * 0.8
    FROM spell sp
    JOIN class_spell cs ON cs.spell_id = sp.id
    JOIN class src ON src.id = cs.class_id
       AND src.name = CASE WHEN r.sub IN ('Eldritch Knight','Arcane Trickster') AND r.caster='none' THEN 'Wizard' ELSE r.name END
    LEFT JOIN w_spell w ON w.name = sp.name
    WHERE sp.level BETWEEN 1 AND v_max AND sp.id NOT IN (SELECT spell_id FROM character_spell WHERE character_id=v_id)
    -- los de nivel más alto pesan algo más (se eligen al subir de nivel)
    ORDER BY -ln(random()) / (COALESCE(w.w, 1) * (1 + sp.level::NUMERIC / GREATEST(v_max,1))) LIMIT v_known;
  END LOOP;

  RETURN v_id;
END $$;

-- ---------------------------------------------------------------------
-- 3. Jugadores
-- ---------------------------------------------------------------------
INSERT INTO player(username, email, country, birth_year, created_at, last_login)
SELECT u || g, lower(u || g) || '@' || (ARRAY['gmail.com','hotmail.com','outlook.es','yahoo.es','protonmail.com'])[1+floor(random()*5)::INT],
       c, 1975 + floor(random()*30)::INT, ts, ts + random() * (TIMESTAMPTZ '2026-11-20' - ts)
FROM (
  SELECT g,
    (ARRAY['Dark','Lucky','Crit','Silent','Mad','Brave','Lazy','Epic','Shy','Grim','Rolling','Tiny','Mega','Wild','Sneaky'])[1+floor(random()*15)::INT] ||
    (ARRAY['Dragon','Goblin','Dice','Mage','Bard','Knight','Owlbear','Mimic','Paladin','Kobold','Lich','Rogue','Druid','Beholder','Gnome'])[1+floor(random()*15)::INT] AS u,
    (SELECT code FROM (VALUES ('ES',45),('MX',12),('AR',10),('CO',6),('CL',5),('PE',3),('US',6),('FR',3),('PT',3),('IT',3),('DE',2),('GB',2)) v(code,w)
       WHERE g > 0 ORDER BY -ln(random())/w LIMIT 1) AS c,
    TIMESTAMPTZ '2023-01-01' + random() * (TIMESTAMPTZ '2026-09-01' - TIMESTAMPTZ '2023-01-01') AS ts
  FROM generate_series(1, 450) g
) x;

-- ---------------------------------------------------------------------
-- 4. Campañas, sesiones, grupos, muertes y asistencia
-- ---------------------------------------------------------------------
CREATE TEMP TABLE camp_meta(campaign_id INT PRIMARY KEY, n_sessions INT, rate NUMERIC);
CREATE TEMP TABLE party(campaign_id INT, character_id INT, from_session INT, to_session INT);

DO $$
DECLARE
  c RECORD; v_camp INT; v_dm INT; v_start DATE; v_status campaign_status; v_n INT; v_rate NUMERIC;
  v_slvl INT; v_party INT; p RECORD; v_char INT; v_lvl INT; v_death INT; v_death_at TIMESTAMPTZ; i INT;
BEGIN
  FOR i IN 1..160 LOOP
    v_start := DATE '2023-02-01' + floor(random() * (DATE '2026-11-15' - DATE '2023-02-01'))::INT;
    SELECT id INTO v_dm FROM player WHERE created_at::DATE <= v_start ORDER BY random() LIMIT 1;
    IF v_dm IS NULL THEN v_start := DATE '2023-06-01'; SELECT id INTO v_dm FROM player ORDER BY created_at LIMIT 1; END IF;

    IF v_start > DATE '2026-10-25' THEN v_status := 'planning';
    ELSIF v_start > DATE '2026-06-01' THEN v_status := 'active';
    ELSE
      SELECT s INTO v_status FROM (VALUES ('finished'::campaign_status,25),('abandoned',30),('active',30),('paused',15)) v(s,w)
        ORDER BY -ln(random())/w LIMIT 1;
    END IF;

    v_n := CASE v_status
      WHEN 'planning'  THEN 0
      WHEN 'abandoned' THEN 2 + floor(random()*7)::INT
      WHEN 'paused'    THEN 5 + floor(random()*20)::INT
      WHEN 'finished'  THEN 15 + floor(random()*45)::INT
      ELSE GREATEST(1, LEAST(75, floor((DATE '2026-11-20' - v_start) / 7.0 * (0.3 + random()*0.5))::INT)) END;
    v_slvl := (SELECT l FROM (VALUES (1,80),(3,12),(5,8)) v(l,w) ORDER BY -ln(random())/w LIMIT 1);
    v_rate := 3.2 + random() * 2.0;   -- sesiones por nivel

    INSERT INTO campaign(name, dm_id, setting, status, start_level, started_at, ended_at)
    VALUES (
      (ARRAY['Shadows of','The Fall of','Heirs of','Curse of','Echoes of','The Lost','Crown of','Blood of',
             'Secrets of','Ashes of','Song of','The Last Days of','Storm over','Tomb of','Masks of'])[1+floor(random()*15)::INT]
      || ' ' ||
      (ARRAY['Neverwinter','Waterdeep','Barovia','the Abyss','Sharn','the Feywild','Icewind Dale','the Dragon Queen',
             'the Underdark','Phandelver','Avernus','Saltmarsh','Chult','the Astral Sea','Baldur''s Gate','Candlekeep',
             'the Sunless Citadel','Mithral Hall','Thay','the Sword Coast'])[1+floor(random()*20)::INT],
      v_dm,
      (SELECT s FROM (VALUES ('Forgotten Realms',45),('Homebrew',25),('Eberron',8),('Ravenloft',6),('Exandria',6),
                             ('Greyhawk',3),('Spelljammer',3),('Planescape',2),('Dragonlance',2)) v(s,w)
        ORDER BY -ln(random())/w LIMIT 1),
      v_status, v_slvl, v_start,
      CASE WHEN v_status IN ('finished','abandoned') THEN v_start + v_n * 8 END)
    RETURNING id INTO v_camp;
    INSERT INTO camp_meta VALUES (v_camp, v_n, v_rate);

    -- Sesiones (aprox. semanales, viernes/sábado por la tarde)
    INSERT INTO game_session(campaign_id, session_number, played_at, duration_min)
    SELECT v_camp, s,
           (v_start + (s-1) * 7 + floor(random()*3)::INT)::TIMESTAMP + TIME '17:00' + random() * INTERVAL '4 hours',
           120 + floor(random()*180)::INT
    FROM generate_series(1, v_n) s;

    -- Grupo: 3-6 jugadores distintos del DM
    v_party := 3 + floor(random()*4)::INT;
    FOR p IN SELECT id FROM player WHERE id <> v_dm ORDER BY random() LIMIT v_party LOOP
      v_lvl := LEAST(20, v_slvl + floor(v_n / v_rate)::INT);
      v_char := pg_temp.make_character(p.id, v_camp, v_lvl, v_start::TIMESTAMPTZ - random() * INTERVAL '10 days');
      INSERT INTO party VALUES (v_camp, v_char, 1, v_n);

      -- Posible muerte (más probable en campañas largas) y personaje de reemplazo
      IF v_n >= 4 AND random() < 0.10 * LEAST(1, v_n / 25.0) + 0.03 THEN
        v_death := 2 + floor(random() * (v_n - 2))::INT;
        SELECT played_at + INTERVAL '2 hours' INTO v_death_at FROM game_session WHERE campaign_id=v_camp AND session_number=v_death;
        UPDATE character SET is_alive = FALSE, died_at = v_death_at,
               level = LEAST(level, GREATEST(1, v_slvl + floor(v_death / v_rate)::INT))
         WHERE id = v_char;
        UPDATE party SET to_session = v_death WHERE character_id = v_char;
        IF v_death < v_n THEN
          v_char := pg_temp.make_character(p.id, v_camp, v_lvl, v_death_at + INTERVAL '1 day');
          INSERT INTO party VALUES (v_camp, v_char, v_death + 1, v_n);
        END IF;
      END IF;
    END LOOP;
  END LOOP;
END $$;

-- Personajes sueltos (sin campaña: one-shots, borradores, "por si acaso")
DO $$
DECLARE p RECORD;
BEGIN
  FOR p IN SELECT id, created_at FROM player, generate_series(1, 2) g
           WHERE random() < 0.8 ORDER BY random() LIMIT 650 LOOP
    PERFORM pg_temp.make_character(p.id, NULL,
              1 + floor(19 * power(random(), 2.5))::INT,
              p.created_at + random() * (TIMESTAMPTZ '2026-11-20' - p.created_at));
  END LOOP;
END $$;

-- Asistencia: cada personaje vivo del grupo va al ~85% de las sesiones
INSERT INTO session_attendance(session_id, character_id)
SELECT gs.id, pa.character_id
FROM party pa
JOIN game_session gs ON gs.campaign_id = pa.campaign_id
                    AND gs.session_number BETWEEN pa.from_session AND pa.to_session
WHERE random() < 0.85 OR gs.session_number = pa.to_session AND pa.to_session <> (SELECT n_sessions FROM camp_meta m WHERE m.campaign_id = pa.campaign_id);
-- (el personaje que muere siempre está presente en la sesión de su muerte)

-- ---------------------------------------------------------------------
-- 5. Encuentros y monstruos
-- ---------------------------------------------------------------------
INSERT INTO encounter(session_id, difficulty, rounds, party_won)
SELECT gs.id, d.diff, 2 + floor(random()*7)::INT,
       random() < CASE d.diff WHEN 'deadly' THEN 0.80 WHEN 'hard' THEN 0.93 ELSE 0.99 END
FROM game_session gs
CROSS JOIN LATERAL generate_series(1, floor(random()*4 + 0*gs.id)::INT) e
CROSS JOIN LATERAL (SELECT x.diff FROM (VALUES ('easy'::encounter_difficulty,20),('medium',40),('hard',30),('deadly',10)) x(diff,w)
                    WHERE e > 0 ORDER BY -ln(random())/x.w LIMIT 1) d;

INSERT INTO encounter_monster(encounter_id, monster_id, quantity, defeated)
SELECT en.id, mo.id, q.qty, CASE WHEN en.party_won THEN q.qty ELSE floor(random()*q.qty)::INT END
FROM encounter en
JOIN game_session gs ON gs.id = en.session_id
JOIN campaign ca ON ca.id = gs.campaign_id
JOIN camp_meta cm ON cm.campaign_id = ca.id
CROSS JOIN LATERAL (SELECT LEAST(20, ca.start_level + floor(gs.session_number / cm.rate))::NUMERIC AS apl) lv
CROSS JOIN LATERAL generate_series(1, 1 + (random() + 0*en.id < 0.45)::INT + (random() < 0.15)::INT) k
CROSS JOIN LATERAL (
   SELECT m.id, m.challenge_rating FROM monster m
   WHERE m.challenge_rating BETWEEN lv.apl / 5.0 AND lv.apl * 1.25 + 0.5 AND k > 0
   ORDER BY random() LIMIT 1) mo
CROSS JOIN LATERAL (SELECT GREATEST(1, LEAST(8, round(lv.apl / GREATEST(mo.challenge_rating, 0.25) * (0.5 + random()))::INT)) AS qty) q
ON CONFLICT DO NOTHING;

UPDATE game_session gs SET xp_awarded = x.xp
FROM (SELECT en.session_id, sum(m.xp * em.defeated) xp
      FROM encounter en JOIN encounter_monster em ON em.encounter_id = en.id JOIN monster m ON m.id = em.monster_id
      GROUP BY en.session_id) x
WHERE x.session_id = gs.id;

-- ---------------------------------------------------------------------
-- 6. Hechizos lanzados (0-5 por personaje lanzador y sesión)
-- ---------------------------------------------------------------------
INSERT INTO spell_cast(session_id, character_id, spell_id, slot_level, encounter_id, cast_at)
SELECT a.session_id, a.character_id, sp.spell_id,
       CASE WHEN sp.level > 0 AND random() < 0.12 THEN LEAST(9, sp.level + 1) ELSE sp.level END,
       CASE WHEN sp.damage_type_id IS NOT NULL OR random() < 0.5 THEN
         (SELECT en.id FROM encounter en WHERE en.session_id = a.session_id AND g > 0 ORDER BY random() LIMIT 1) END,
       gs.played_at + random() * make_interval(mins => gs.duration_min)
FROM session_attendance a
JOIN game_session gs ON gs.id = a.session_id
CROSS JOIN LATERAL generate_series(1, floor(random() * 6 + 0*a.character_id)::INT) g
CROSS JOIN LATERAL (
   SELECT cs.spell_id, s.level, s.damage_type_id
   FROM character_spell cs JOIN spell s ON s.id = cs.spell_id
   LEFT JOIN w_spell w ON w.name = s.name
   WHERE cs.character_id = a.character_id AND cs.prepared AND g > 0
   -- se lanzan más los trucos y menos los rituales/resurrecciones (se eligen mucho pero se usan poco)
   ORDER BY -ln(random()) / (COALESCE(w.w,1)
            * CASE WHEN s.level = 0 THEN 2.5 ELSE 1 END
            * CASE WHEN s.name IN ('Revivify','Raise Dead','Resurrection','True Resurrection','Wish','Find Familiar',
                                   'Teleportation Circle','Heroes'' Feast','Animate Dead','Plane Shift','Gate') THEN 0.12
                   WHEN s.ritual OR s.casting_time = 'minute' THEN 0.3 ELSE 1 END) LIMIT 1) sp;

-- ---------------------------------------------------------------------
-- 7. Tiradas de d20
-- ---------------------------------------------------------------------
INSERT INTO dice_roll(session_id, character_id, type, natural_roll, modifier, rolled_at)
SELECT a.session_id, a.character_id, t.type, 1 + floor(random()*20)::INT,
       CASE t.type
         WHEN 'attack'       THEN floor((GREATEST(ch.strength, ch.dexterity) - 10) / 2.0)::INT + 2 + (ch.level - 1) / 4
         WHEN 'initiative'   THEN floor((ch.dexterity - 10) / 2.0)::INT
         WHEN 'death_save'   THEN 0
         ELSE floor(random() * 9)::INT - 1 END,
       gs.played_at + random() * make_interval(mins => gs.duration_min)
FROM session_attendance a
JOIN game_session gs ON gs.id = a.session_id
JOIN character ch ON ch.id = a.character_id
CROSS JOIN LATERAL (
   SELECT 'initiative'::roll_type AS type, 1 + floor(random()*2 + 0*a.character_id)::INT AS n
   UNION ALL SELECT 'attack',        2 + floor(random()*8 + 0*a.session_id)::INT
   UNION ALL SELECT 'saving_throw',  floor(random()*4 + 0*a.session_id)::INT
   UNION ALL SELECT 'ability_check', 1 + floor(random()*5 + 0*a.session_id)::INT
   UNION ALL SELECT 'death_save',    CASE WHEN random() + 0*a.session_id < 0.04 THEN 1 + floor(random()*3)::INT ELSE 0 END
) t
CROSS JOIN LATERAL generate_series(1, t.n) k;
-- NOTA: el '+ 0*a.x' obliga a PostgreSQL a recalcular random() por cada fila
-- (si no, materializa la subconsulta una sola vez y todas salen iguales).

-- ---------------------------------------------------------------------
-- 8. Ajustes finales
-- ---------------------------------------------------------------------
UPDATE player p SET last_login = GREATEST(p.last_login, x.last_play)
FROM (SELECT ch.player_id, max(gs.played_at) last_play FROM session_attendance a
      JOIN character ch ON ch.id = a.character_id JOIN game_session gs ON gs.id = a.session_id
      GROUP BY ch.player_id) x
WHERE x.player_id = p.id;

ANALYZE;
