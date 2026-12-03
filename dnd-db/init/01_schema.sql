-- =====================================================================
--  D&D 5e - Base de datos para la API de observabilidad
--  01_schema.sql  ->  Estructura (tablas, tipos, índices)
--
--  Dos bloques:
--   * CATÁLOGO  : datos de reglas (razas, clases, hechizos, objetos...)
--   * ACTIVIDAD : lo que hacen los jugadores (personajes, partidas,
--                 hechizos lanzados, tiradas...). De aquí salen las métricas.
-- =====================================================================

-- ---------- Tipos ENUM (propios de PostgreSQL, no existen en MySQL) ----------
CREATE TYPE creature_size   AS ENUM ('Tiny','Small','Medium','Large','Huge','Gargantuan');
CREATE TYPE caster_type     AS ENUM ('none','full','half','pact');
CREATE TYPE item_rarity     AS ENUM ('mundane','common','uncommon','rare','very_rare','legendary','artifact');
CREATE TYPE casting_time    AS ENUM ('action','bonus_action','reaction','minute','ritual_long');
CREATE TYPE campaign_status AS ENUM ('planning','active','paused','finished','abandoned');
CREATE TYPE roll_type       AS ENUM ('attack','damage','saving_throw','ability_check','initiative','death_save');
CREATE TYPE encounter_difficulty AS ENUM ('easy','medium','hard','deadly');

-- =====================================================================
--                              CATÁLOGO
-- =====================================================================

CREATE TABLE ability (
    id          SMALLSERIAL PRIMARY KEY,
    code        CHAR(3)     NOT NULL UNIQUE,      -- STR, DEX...
    name        VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE skill (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(30) NOT NULL UNIQUE,
    ability_id  SMALLINT    NOT NULL REFERENCES ability(id)
);

CREATE TABLE damage_type (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE magic_school (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE alignment (
    id          SMALLSERIAL PRIMARY KEY,
    code        CHAR(2)     NOT NULL UNIQUE,      -- LG, CN...
    name        VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE language (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(30) NOT NULL UNIQUE,
    is_exotic   BOOLEAN     NOT NULL DEFAULT FALSE
);

-- Razas y subrazas en la misma tabla (parent_id = raza base)
CREATE TABLE race (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(40)   NOT NULL UNIQUE,
    parent_id   INT           REFERENCES race(id),
    size        creature_size NOT NULL DEFAULT 'Medium',
    speed_ft    SMALLINT      NOT NULL DEFAULT 30,
    darkvision_ft SMALLINT    NOT NULL DEFAULT 0,
    source_book VARCHAR(10)   NOT NULL DEFAULT 'PHB'
);

CREATE TABLE race_ability_bonus (
    race_id     INT      NOT NULL REFERENCES race(id) ON DELETE CASCADE,
    ability_id  SMALLINT NOT NULL REFERENCES ability(id),
    bonus       SMALLINT NOT NULL,
    PRIMARY KEY (race_id, ability_id)
);

CREATE TABLE race_language (
    race_id     INT      NOT NULL REFERENCES race(id) ON DELETE CASCADE,
    language_id SMALLINT NOT NULL REFERENCES language(id),
    PRIMARY KEY (race_id, language_id)
);

CREATE TABLE class (
    id                   SERIAL PRIMARY KEY,
    name                 VARCHAR(20) NOT NULL UNIQUE,
    hit_die              SMALLINT    NOT NULL CHECK (hit_die IN (6,8,10,12)),
    primary_ability_id   SMALLINT    NOT NULL REFERENCES ability(id),
    caster               caster_type NOT NULL DEFAULT 'none',
    spell_ability_id     SMALLINT    REFERENCES ability(id),
    subclass_level       SMALLINT    NOT NULL,          -- nivel al que elige subclase
    skill_choices        SMALLINT    NOT NULL           -- nº de habilidades a elegir
);

CREATE TABLE class_saving_throw (
    class_id    INT      NOT NULL REFERENCES class(id) ON DELETE CASCADE,
    ability_id  SMALLINT NOT NULL REFERENCES ability(id),
    PRIMARY KEY (class_id, ability_id)
);

CREATE TABLE class_skill_option (
    class_id    INT      NOT NULL REFERENCES class(id) ON DELETE CASCADE,
    skill_id    SMALLINT NOT NULL REFERENCES skill(id),
    PRIMARY KEY (class_id, skill_id)
);

CREATE TABLE subclass (
    id          SERIAL PRIMARY KEY,
    class_id    INT         NOT NULL REFERENCES class(id) ON DELETE CASCADE,
    name        VARCHAR(40) NOT NULL,
    source_book VARCHAR(10) NOT NULL DEFAULT 'PHB',
    UNIQUE (class_id, name)
);

CREATE TABLE background (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE background_skill (
    background_id INT      NOT NULL REFERENCES background(id) ON DELETE CASCADE,
    skill_id      SMALLINT NOT NULL REFERENCES skill(id),
    PRIMARY KEY (background_id, skill_id)
);

CREATE TABLE feat (
    id                 SERIAL PRIMARY KEY,
    name               VARCHAR(40) NOT NULL UNIQUE,
    ability_bonus_id   SMALLINT REFERENCES ability(id),   -- si da +1 fijo
    source_book        VARCHAR(10) NOT NULL DEFAULT 'PHB'
);

CREATE TABLE spell (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(50)  NOT NULL UNIQUE,
    level           SMALLINT     NOT NULL CHECK (level BETWEEN 0 AND 9),  -- 0 = truco
    school_id       SMALLINT     NOT NULL REFERENCES magic_school(id),
    casting_time    casting_time NOT NULL DEFAULT 'action',
    concentration   BOOLEAN      NOT NULL DEFAULT FALSE,
    ritual          BOOLEAN      NOT NULL DEFAULT FALSE,
    damage_type_id  SMALLINT     REFERENCES damage_type(id),
    is_healing      BOOLEAN      NOT NULL DEFAULT FALSE
);

-- Qué clases tienen acceso a cada hechizo (N:M)
CREATE TABLE class_spell (
    class_id    INT NOT NULL REFERENCES class(id) ON DELETE CASCADE,
    spell_id    INT NOT NULL REFERENCES spell(id) ON DELETE CASCADE,
    PRIMARY KEY (class_id, spell_id)
);

CREATE TABLE item_category (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(30) NOT NULL UNIQUE      -- Simple Weapon, Armor...
);

CREATE TABLE item (
    id                  SERIAL PRIMARY KEY,
    name                VARCHAR(60)  NOT NULL UNIQUE,
    category_id         SMALLINT     NOT NULL REFERENCES item_category(id),
    rarity              item_rarity  NOT NULL DEFAULT 'mundane',
    cost_gp             NUMERIC(10,2),
    weight_lb           NUMERIC(6,2),
    damage_dice         VARCHAR(10),                 -- '1d8', '2d6'
    damage_type_id      SMALLINT REFERENCES damage_type(id),
    armor_class         SMALLINT,                    -- AC base de armaduras
    requires_attunement BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE monster_type (
    id          SMALLSERIAL PRIMARY KEY,
    name        VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE monster (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(50)   NOT NULL UNIQUE,
    type_id         SMALLINT      NOT NULL REFERENCES monster_type(id),
    size            creature_size NOT NULL,
    challenge_rating NUMERIC(5,3) NOT NULL,          -- 0.125, 0.25, 0.5, 1...
    hit_points      INT           NOT NULL,
    armor_class     SMALLINT      NOT NULL,
    xp              INT           NOT NULL
);

-- =====================================================================
--                              ACTIVIDAD
-- =====================================================================

CREATE TABLE player (
    id          SERIAL PRIMARY KEY,
    username    VARCHAR(40)  NOT NULL UNIQUE,
    email       VARCHAR(120) NOT NULL UNIQUE,
    country     CHAR(2)      NOT NULL,              -- ISO 3166 (ES, MX, AR...)
    birth_year  SMALLINT,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    last_login  TIMESTAMPTZ
);

CREATE TABLE campaign (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(80)     NOT NULL,
    dm_id       INT             NOT NULL REFERENCES player(id),
    setting     VARCHAR(40)     NOT NULL,           -- Forgotten Realms, Eberron, Homebrew...
    status      campaign_status NOT NULL DEFAULT 'planning',
    start_level SMALLINT        NOT NULL DEFAULT 1,
    started_at  DATE            NOT NULL,
    ended_at    DATE
);

CREATE TABLE character (
    id              SERIAL PRIMARY KEY,
    player_id       INT         NOT NULL REFERENCES player(id) ON DELETE CASCADE,
    campaign_id     INT         REFERENCES campaign(id) ON DELETE SET NULL,  -- NULL = sin campaña
    name            VARCHAR(60) NOT NULL,
    race_id         INT         NOT NULL REFERENCES race(id),     -- raza o subraza concreta
    background_id   INT         NOT NULL REFERENCES background(id),
    alignment_id    SMALLINT    NOT NULL REFERENCES alignment(id),
    level           SMALLINT    NOT NULL CHECK (level BETWEEN 1 AND 20),  -- nivel total
    max_hp          INT         NOT NULL,
    strength        SMALLINT    NOT NULL,
    dexterity       SMALLINT    NOT NULL,
    constitution    SMALLINT    NOT NULL,
    intelligence    SMALLINT    NOT NULL,
    wisdom          SMALLINT    NOT NULL,
    charisma        SMALLINT    NOT NULL,
    gold            NUMERIC(10,2) NOT NULL DEFAULT 0,
    is_alive        BOOLEAN     NOT NULL DEFAULT TRUE,
    died_at         TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Multiclase: un personaje puede tener varias clases con niveles
CREATE TABLE character_class (
    character_id INT      NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    class_id     INT      NOT NULL REFERENCES class(id),
    subclass_id  INT      REFERENCES subclass(id),
    levels       SMALLINT NOT NULL CHECK (levels BETWEEN 1 AND 20),
    is_primary   BOOLEAN  NOT NULL DEFAULT FALSE,
    PRIMARY KEY (character_id, class_id)
);

CREATE TABLE character_skill (
    character_id INT      NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    skill_id     SMALLINT NOT NULL REFERENCES skill(id),
    expertise    BOOLEAN  NOT NULL DEFAULT FALSE,
    PRIMARY KEY (character_id, skill_id)
);

CREATE TABLE character_feat (
    character_id INT NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    feat_id      INT NOT NULL REFERENCES feat(id),
    taken_at_level SMALLINT NOT NULL,
    PRIMARY KEY (character_id, feat_id)
);

CREATE TABLE character_language (
    character_id INT      NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    language_id  SMALLINT NOT NULL REFERENCES language(id),
    PRIMARY KEY (character_id, language_id)
);

-- Hechizos conocidos / preparados ("hechizos elegidos")
CREATE TABLE character_spell (
    character_id INT     NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    spell_id     INT     NOT NULL REFERENCES spell(id),
    class_id     INT     NOT NULL REFERENCES class(id),       -- por qué clase lo conoce
    prepared     BOOLEAN NOT NULL DEFAULT TRUE,
    learned_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (character_id, spell_id)
);

CREATE TABLE character_item (
    id           SERIAL PRIMARY KEY,
    character_id INT      NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    item_id      INT      NOT NULL REFERENCES item(id),
    quantity     SMALLINT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    equipped     BOOLEAN  NOT NULL DEFAULT FALSE,
    attuned      BOOLEAN  NOT NULL DEFAULT FALSE,
    acquired_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE game_session (
    id             SERIAL PRIMARY KEY,
    campaign_id    INT         NOT NULL REFERENCES campaign(id) ON DELETE CASCADE,
    session_number SMALLINT    NOT NULL,
    played_at      TIMESTAMPTZ NOT NULL,
    duration_min   SMALLINT    NOT NULL,
    xp_awarded     INT         NOT NULL DEFAULT 0,
    UNIQUE (campaign_id, session_number)
);

CREATE TABLE session_attendance (
    session_id   INT NOT NULL REFERENCES game_session(id) ON DELETE CASCADE,
    character_id INT NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    PRIMARY KEY (session_id, character_id)
);

CREATE TABLE encounter (
    id          SERIAL PRIMARY KEY,
    session_id  INT NOT NULL REFERENCES game_session(id) ON DELETE CASCADE,
    difficulty  encounter_difficulty NOT NULL,
    rounds      SMALLINT NOT NULL,
    party_won   BOOLEAN  NOT NULL DEFAULT TRUE
);

CREATE TABLE encounter_monster (
    encounter_id INT      NOT NULL REFERENCES encounter(id) ON DELETE CASCADE,
    monster_id   INT      NOT NULL REFERENCES monster(id),
    quantity     SMALLINT NOT NULL DEFAULT 1,
    defeated     SMALLINT NOT NULL DEFAULT 0,
    PRIMARY KEY (encounter_id, monster_id)
);

-- Cada hechizo lanzado en partida (evento -> ideal para Counters)
CREATE TABLE spell_cast (
    id           BIGSERIAL PRIMARY KEY,
    session_id   INT      NOT NULL REFERENCES game_session(id) ON DELETE CASCADE,
    character_id INT      NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    spell_id     INT      NOT NULL REFERENCES spell(id),
    slot_level   SMALLINT NOT NULL CHECK (slot_level BETWEEN 0 AND 9),
    encounter_id INT      REFERENCES encounter(id) ON DELETE SET NULL,
    cast_at      TIMESTAMPTZ NOT NULL
);

-- Cada tirada d20 (evento -> ideal para Histogramas)
CREATE TABLE dice_roll (
    id           BIGSERIAL PRIMARY KEY,
    session_id   INT       NOT NULL REFERENCES game_session(id) ON DELETE CASCADE,
    character_id INT       NOT NULL REFERENCES character(id) ON DELETE CASCADE,
    type         roll_type NOT NULL,
    natural_roll SMALLINT  NOT NULL CHECK (natural_roll BETWEEN 1 AND 20),
    modifier     SMALLINT  NOT NULL DEFAULT 0,
    total        SMALLINT  GENERATED ALWAYS AS (natural_roll + modifier) STORED,
    rolled_at    TIMESTAMPTZ NOT NULL
);

-- ---------- Índices para las consultas de métricas ----------
CREATE INDEX idx_character_player      ON character(player_id);
CREATE INDEX idx_character_campaign    ON character(campaign_id);
CREATE INDEX idx_character_race        ON character(race_id);
CREATE INDEX idx_character_class_class ON character_class(class_id);
CREATE INDEX idx_character_spell_spell ON character_spell(spell_id);
CREATE INDEX idx_character_item_char   ON character_item(character_id);
CREATE INDEX idx_session_campaign      ON game_session(campaign_id);
CREATE INDEX idx_attendance_character  ON session_attendance(character_id);
CREATE INDEX idx_spell_cast_spell      ON spell_cast(spell_id);
CREATE INDEX idx_spell_cast_character  ON spell_cast(character_id);
CREATE INDEX idx_spell_cast_session    ON spell_cast(session_id);
CREATE INDEX idx_dice_roll_character   ON dice_roll(character_id);
CREATE INDEX idx_dice_roll_type        ON dice_roll(type);
CREATE INDEX idx_encounter_session     ON encounter(session_id);
