# 🐉 dnd-proyecto

Proyecto de prácticas en **LessThanThree**: una API REST de Dungeons & Dragons construida desde cero para practicar **montaje de una API, dockerización e instrumentalización con Prometheus**.

```
PostgreSQL  ──▶  API Spring Boot  ──▶  /actuator/prometheus  ──▶  Prometheus
 (datos)          (endpoints REST)       (métricas)                 (recoge y grafica)
```

Todo funciona en contenedores Docker.

---

## 📁 Estructura

```
dnd-proyecto/
├── dnd-db/                  Base de datos PostgreSQL + pgAdmin
│   ├── docker-compose.yml
│   ├── .env                 usuario, contraseña y puertos (valores de prueba)
│   ├── init/                scripts SQL que crean y rellenan la BD la primera vez
│   │   ├── 01_schema.sql      tablas, tipos ENUM e índices
│   │   ├── 02_catalog.sql     razas, clases, hechizos, objetos, monstruos...
│   │   ├── 03_seed_data.sql   jugadores, campañas, personajes, partidas (datos simulados)
│   │   └── 04_views.sql       vistas de estadísticas (v_*)
│   └── README.md            detalle del modelo de datos
│
└── dnd-api/dnd-api/         API Spring Boot (Java 21) + Prometheus
    ├── Dockerfile           compila con Maven y ejecuta con un JRE ligero
    ├── compose.yaml         servicios api + prometheus
    ├── prometheus.yml       configuración de Prometheus (lee la API cada 5 s)
    ├── pom.xml
    └── src/main/java/com/lessthanthree/dndapi/
        ├── catalog/         razas, características, clases, hechizos
        └── character/       personajes (listado paginado)
```

---

## 🧰 Tecnologías

| Pieza | Tecnología |
|---|---|
| Base de datos | PostgreSQL 16 (Docker) + pgAdmin |
| API | Java 21, Spring Boot 4, Spring Data JPA / Hibernate |
| Métricas | Spring Boot Actuator + Micrometer |
| Monitorización | Prometheus |
| Contenedores | Docker + Docker Compose |

---

## 🚀 Cómo arrancarlo

Sólo hace falta **Docker Desktop**. No hay que instalar Java, Maven ni PostgreSQL.

**1. Base de datos** (primero, porque crea la red de Docker que usa la API):
```bash
cd dnd-db
docker compose up -d
```
La primera vez tarda unos 30 s porque genera todos los datos.

**2. API + Prometheus:**
```bash
cd dnd-api/dnd-api
docker compose up -d --build
```

**Parar** (los datos se conservan en un volumen):
```bash
docker compose down        # en cada carpeta
```

---

## 🔗 Qué probar

| Servicio | URL |
|---|---|
| API | http://localhost:8080 |
| Estado de la API | http://localhost:8080/actuator/health |
| Métricas (formato Prometheus) | http://localhost:8080/actuator/prometheus |
| Prometheus | http://localhost:9091 |
| pgAdmin | http://localhost:5050 (contraseña de la BD: `dnd_pass`) |

### Endpoints de la API

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/races` | Todas las razas y subrazas |
| GET | `/races/{id}` | Una raza (404 si no existe) |
| GET | `/abilities` · `/abilities/{id}` | Características (STR, DEX, CON...) |
| GET | `/classes` · `/classes/{id}` | Clases de personaje (con DTO) |
| GET | `/spells?level=3&school=Evocation` | Hechizos con filtros opcionales |
| GET | `/characters?page=0&size=20&sort=level,desc` | Personajes paginados y ordenables |

### Consultas de ejemplo en Prometheus

```promql
# Peticiones recibidas por endpoint
http_server_requests_seconds_count{uri!="/actuator/prometheus"}

# Peticiones por segundo (último minuto)
rate(http_server_requests_seconds_count{uri!="/actuator/prometheus"}[1m])

# Tiempo medio de respuesta por endpoint
rate(http_server_requests_seconds_sum[1m]) / rate(http_server_requests_seconds_count[1m])
```

---

## 🗄️ La base de datos

Una base de datos grande de D&D 5e pensada para sacar métricas interesantes:

- **Catálogo:** 41 razas y subrazas, 13 clases, 104 subclases, 215 hechizos, 152 objetos, 115 monstruos, 54 dotes.
- **Actividad simulada:** 450 jugadores, 160 campañas, ~1.400 personajes, ~4.000 sesiones, ~26.000 hechizos lanzados y ~176.000 tiradas de d20.
- Los datos tienen **sesgos realistas** (combinaciones raza/clase populares, hechizos favoritos, multiclases típicas...) y se generan con semilla fija, así que siempre salen iguales.

Más detalle en [`dnd-db/README.md`](dnd-db/README.md).

---

## ✅ Estado

- [x] Base de datos PostgreSQL en Docker con datos de prueba
- [x] API Spring Boot conectada a PostgreSQL
- [x] API dockerizada (Dockerfile multi-stage)
- [x] Endpoints de catálogo y personajes, con DTOs, filtros y paginación
- [x] Métricas expuestas con Actuator + Micrometer
- [x] Prometheus recogiendo las métricas de la API
- [ ] Endpoints de acciones de juego (lanzar hechizos, tirar dados)
- [ ] Métricas propias: `dnd_spells_cast_total`, tiradas de d20...
- [ ] Dashboards en Grafana
