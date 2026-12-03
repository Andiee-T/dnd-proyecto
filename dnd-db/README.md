# 🐉 dnd-db — Base de datos D&D 5e en PostgreSQL

Base de datos para la API de prácticas (montaje → instrumentalización → Docker → Prometheus).
Incluye el **catálogo de reglas** y **actividad simulada de jugadores** con sesgos realistas, para que las métricas tengan algo interesante que contar.

| Qué hay | Cantidad |
|---|---|
| Razas / subrazas | 41 |
| Clases / subclases | 13 / 104 |
| Hechizos (con acceso por clase) | 215 (613 relaciones) |
| Objetos (armas, armaduras, mágicos…) | 152 |
| Monstruos | 115 |
| Dotes / trasfondos | 54 / 20 |
| Jugadores | 450 |
| Campañas | 160 |
| Personajes (con multiclase, dotes, inventario…) | ~1.400 |
| Sesiones de juego | ~4.000 |
| Hechizos lanzados | ~26.600 |
| Tiradas de d20 | ~176.000 |

Los datos se generan con **semilla fija**: siempre salen los mismos números, así tú y tu tutor veis lo mismo.

---

## 1. ¿Por qué no sirve XAMPP / MySQL Workbench?

XAMPP trae **MySQL/MariaDB** y Workbench **sólo** sabe hablar con MySQL. PostgreSQL es otro motor distinto. Opciones:

- ✅ **Docker (recomendado)**: ya tienes Docker Desktop, no instalas nada más y es justo lo que vais a practicar.
- Instalador oficial de PostgreSQL para Windows (trae pgAdmin). Funciona, pero luego tendrías que dockerizarlo igualmente.

No hay conflicto con XAMPP: MySQL usa el puerto **3306** y PostgreSQL el **5432**.

---

## 2. Estructura

```
dnd-db/
├── docker-compose.yml      # PostgreSQL 16 + pgAdmin (interfaz web)
├── .env                    # usuario, contraseña, puertos
├── pgadmin/servers.json    # deja la conexión de pgAdmin ya creada
└── init/                   # se ejecutan en orden la PRIMERA vez que arranca
    ├── 01_schema.sql       # tablas, tipos ENUM, índices
    ├── 02_catalog.sql      # razas, clases, hechizos, objetos, monstruos...
    ├── 03_seed_data.sql    # jugadores, campañas, personajes, partidas...
    └── 04_views.sql        # vistas de métricas (v_*)
```

---

## 3. Arrancar

Desde la carpeta `dnd-db` (en Warp):

```bash
docker compose up -d
docker compose logs -f postgres     # espera a ver "database system is ready to accept connections"
```

La primera vez tarda unos **20-30 s** porque genera todos los datos. Comprueba que todo está:

```bash
docker exec -it dnd-postgres psql -U dnd_user -d dnd -c "SELECT * FROM v_summary;"
```

### Conectarse

| Herramienta | Cómo |
|---|---|
| **pgAdmin** (web) | http://localhost:5050 → servidor "D&D (Docker)" ya creado → contraseña `dnd_pass` |
| **DBeaver** (escritorio, también vale para MySQL) | PostgreSQL · host `localhost` · puerto `5432` · BD `dnd` · usuario `dnd_user` · pass `dnd_pass` |
| **VS Code** | extensión *SQLTools* + driver PostgreSQL, mismos datos |
| **Terminal** | `docker exec -it dnd-postgres psql -U dnd_user -d dnd` |

Comandos útiles dentro de `psql`: `\dt` (tablas), `\dv` (vistas), `\d character` (describir tabla), `\q` (salir).

### ⚠️ Reiniciar desde cero

Los scripts de `init/` **sólo se ejecutan si el volumen está vacío**. Si cambias algún `.sql`:

```bash
docker compose down -v    # -v borra el volumen con los datos
docker compose up -d
```

---

## 4. Modelo de datos

**Catálogo (reglas)**
`ability`, `skill`, `damage_type`, `magic_school`, `alignment`, `language`,
`race` (+ subrazas con `parent_id`), `race_ability_bonus`, `race_language`,
`class`, `class_saving_throw`, `class_skill_option`, `subclass`,
`background`, `background_skill`, `feat`, `spell`, `class_spell`,
`item_category`, `item`, `monster_type`, `monster`.

**Actividad (de aquí salen las métricas)**

```
player ──< character >── race / background / alignment
  │           ├──< character_class >── class / subclass   (multiclase)
  │           ├──< character_spell >── spell              (hechizos ELEGIDOS)
  │           ├──< character_item  >── item
  │           ├──< character_feat / character_skill / character_language
  │           │
  └──< campaign (dm) ──< game_session ──< session_attendance >── character
                              ├──< encounter ──< encounter_monster >── monster
                              ├──< spell_cast   (hechizos LANZADOS, evento)
                              └──< dice_roll    (tiradas d20, evento)
```

Los nombres de tablas/columnas están en inglés (lo habitual en una API) y los de razas, hechizos, etc. son los oficiales en inglés, que es como aparecen en todas partes.

### Sesgos que hay metidos (para que las métricas "digan algo")
- Clases y razas con popularidad distinta, y **afinidad raza/clase** (Tiefling+Warlock, High Elf+Wizard, Half-Orc+Barbarian, Rock Gnome+Artificer…).
- Multiclases típicas (Paladin/Warlock, Sorcerer/Warlock, Fighter/Rogue…).
- Hechizos populares (Healing Word, Shield, Misty Step, Fireball, Eldritch Blast…); los trucos se lanzan mucho más y Revivify se elige mucho pero se lanza poco.
- Dotes según clase (Great Weapon Master en bárbaros, War Caster en clérigos…).
- Personajes que mueren en campaña y son sustituidos por otro del mismo jugador.
- El nivel de los personajes depende de cuántas sesiones lleva la campaña.

---

## 5. Vistas de métricas

| Vista | Qué responde |
|---|---|
| `v_class_popularity` | Clases más jugadas (+ %) |
| `v_race_popularity` | Razas/subrazas más jugadas |
| `v_race_class_combos` | Combinaciones raza/clase más numerosas (con ranking) |
| `v_subclass_popularity` | Subclases más elegidas (ranking dentro de cada clase) |
| `v_multiclass_combos` | Multiclases más comunes |
| `v_spells_chosen` | Hechizos más **elegidos** |
| `v_spells_cast` | Hechizos más **lanzados** (nivel medio de espacio, upcasts) |
| `v_school_usage` | Escuelas de magia por uso |
| `v_most_played_characters` | Personajes con más sesiones jugadas |
| `v_feat_popularity` | Dotes más elegidas |
| `v_magic_item_popularity` | Objetos mágicos más repartidos |
| `v_player_luck` | Nat 20 / nat 1 y media del d20 por jugador |
| `v_d20_distribution` | Distribución de tiradas (ideal para un histograma) |
| `v_monster_kills` | Monstruos más derrotados |
| `v_deaths_by_class` | Tasa de muerte por clase |
| `v_campaign_activity` | Sesiones, duración media y jugadores por campaña |
| `v_summary` | Resumen general en una fila |

```sql
SELECT * FROM v_race_class_combos LIMIT 10;
SELECT * FROM v_spells_cast       LIMIT 10;
SELECT * FROM v_subclass_popularity WHERE rank_in_class = 1;
```

---

## 6. MySQL → PostgreSQL (chuleta rápida)

| MySQL | PostgreSQL |
|---|---|
| `INT AUTO_INCREMENT` | `SERIAL` / `BIGSERIAL` (o `GENERATED ALWAYS AS IDENTITY`) |
| `ENUM('a','b')` en la columna | `CREATE TYPE x AS ENUM (...)` y se reutiliza |
| `DATETIME` | `TIMESTAMPTZ` (con zona horaria) |
| `TINYINT(1)` | `BOOLEAN` de verdad |
| `` `columna` `` | `"columna"` (mejor no necesitarlo) |
| `LIKE` sin mayúsculas | `ILIKE` |
| `IFNULL()` | `COALESCE()` |
| `SHOW TABLES` | `\dt` en psql |
| `COUNT(CASE WHEN ...)` | `count(*) FILTER (WHERE ...)` |

---

## 7. Conectar la API (Spring Boot)

`pom.xml`:
```xml
<dependency>
  <groupId>org.postgresql</groupId>
  <artifactId>postgresql</artifactId>
  <scope>runtime</scope>
</dependency>
```

`application.properties`:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/dnd
spring.datasource.username=dnd_user
spring.datasource.password=dnd_pass
spring.jpa.hibernate.ddl-auto=validate   # la BD ya existe: que Hibernate NO la toque
spring.jpa.open-in-view=false
```

Cuando la API vaya **dentro** del mismo `docker-compose`, cambia `localhost` por `postgres` (el nombre del servicio): dentro de la red de Docker, `localhost` es el propio contenedor de la API.

---

## 8. Ideas para Prometheus (para más adelante)

| Tipo de métrica | Ejemplo con esta BD |
|---|---|
| **Counter** (sólo sube) | `dnd_spells_cast_total{spell="Fireball", school="Evocation"}` cada vez que la API registra un lanzamiento |
| **Counter** | `dnd_characters_created_total{race="Tiefling", class="Warlock"}` |
| **Gauge** (sube y baja) | `dnd_active_campaigns`, `dnd_characters_alive` (leyendo `v_summary`) |
| **Histogram** | `dnd_d20_roll` con buckets 1..20, o la duración de sesiones |

⚠️ Ojo con la **cardinalidad**: cada combinación distinta de labels es una serie nueva en Prometheus. `race × class` (~35 × 13) está bien; meter `character_name` o `username` como label no.
