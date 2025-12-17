# 📊 ETL de Instrumentos Musicales - Pandas & PySpark

## 📋 Descripción del Proyecto

Este proyecto implementa un **pipeline ETL (Extracción, Transformación, Carga)** completo para procesar datos de instrumentos musicales utilizando dos arquitecturas diferentes:

1. **Pandas** (procesamiento secuencial/local)
2. **PySpark** (procesamiento distribuido)

Ambas implementaciones generan el **mismo modelo dimensional** en una base de datos SQLite, demostrando que independientemente del framework utilizado, se pueden obtener resultados equivalentes con diferentes enfoques.

**Objetivo:** Comparar ambos frameworks, aprender cómo funcionan, y entender el concepto de Data Warehouse con un modelo dimensional (Star Schema).

---

## 🔄 Explicación de Cada Fase

### **FASE 1: EXTRACCIÓN (Extract)**
- **Entrada:** Archivo CSV (`musical_instruments.csv`)
- **Herramienta Pandas:** `pd.read_csv()`
- **Herramienta PySpark:** `spark.read.csv()`
- **Resultado:** DataFrame con ~9,500 registros cargados en memoria

### **FASE 2: TRANSFORMACIÓN (Transform)**
Se aplican transformaciones al dataset:

1. **Normalización de datos:**
   - Nombres de columnas en minúsculas
   - Remoción de espacios en blanco

2. **Limpieza de valores:**
   - Reemplazar valores problemáticos (`?`, `N/A`, `Unknown`) por `NaN`
   - Eliminar duplicados

3. **Relleno de valores faltantes:**
   - Columnas numéricas: relleno con mediana
   - Columnas categóricas: relleno con `'Unknown'`

4. **Creación de columnas derivadas:**
   - `price_normalized`: Precio normalizado 0-1
   - `price_category`: Categoría de precio (Bajo/Medio/Alto/Premium)
   - `condition_score`: Score numérico por condición (0-3)

### **FASE 3: CARGA (Load)**
- **Herramienta:** SQLite con SQLAlchemy
- **Salida:** Base de datos relacional con 4 tablas
- **Ubicación:** `warehouse/warehouse_pandas.db` y `warehouse/warehouse_pyspark.db`

---

## 🛠️ Herramientas Utilizadas

### **Librerías Python**

| Herramienta | Uso |
|------------|-----|
| **Pandas** | Manipulación y transformación de datos (DataFrame) |
| **NumPy** | Operaciones numéricas y álgebra lineal |
| **PySpark** | Procesamiento distribuido de datos |
| **SQLAlchemy** | ORM para conectar con SQLite |
| **SQLite3** | Base de datos relacional lightweight |
| **Pathlib** | Manejo de rutas del sistema de archivos |

### **Tecnologías**

- **SQLite**: Base de datos SQL embebida (sin servidor)
- **Star Schema**: Modelo dimensional con 1 tabla de hechos y 3 dimensiones
- **SQL**: Para consultas y análisis de datos

---

## 📁 Estructura de Carpetas

```
proyecto/
├── 📄 musical_instruments.csv       # Dataset de entrada
├── 📄 README.md                     # Este archivo
│
├── 📂 notebooks/
│   ├── 01_pandas.ipynb              # ETL con Pandas (25 celdas)
│   └── 02_pyspark.ipynb             # ETL con PySpark (25 celdas)
│   └──📂 notebooks/
│        ├── warehouse_pandas.db          # Base de datos generada por Pandas
│        ├── warehouse_pyspark.db         # Base de datos generada por PySpark
│
├── 📂 warehouse/
│   ├── modelo_datawarehouse_pandas.sql
│   └── modelo_datawarehouse_pyspark.sql
│
├── 📂 docs/
│   └── ...documentación
│
├── 🐳 Dockerfile                    # Para ejecutar en contenedor Docker
├── requirements.txt
```

---

## 🚀 Instrucciones de Ejecución

### **Opción 1: SIN Docker (Recomendado para desarrollo)**

#### Requisitos:
```bash
Python 3.8+
pip install pandas numpy pyspark sqlalchemy
```

#### Pasos:

1. **Clonar o descargar el proyecto:**
```bash
cd "tu_ruta/Proyecto Sistemas Big Data"
```

2. **Ejecutar el notebook de Pandas:**
```bash
jupyter notebook notebooks/01_pandas.ipynb
```
- En VS Code: Click derecho → "Ejecutar todo"
- O ejecutar celda por celda con Shift+Enter

3. **Ejecutar el notebook de PySpark:**
```bash
jupyter notebook notebooks/02_pyspark.ipynb
```

4. **Verificar que se crearon las bases de datos:**
```bash
python check_project.py
```

#### Resultado esperado:
```
✓ warehouse/warehouse_pandas.db (creada)
✓ warehouse/warehouse_pyspark.db (creada)
✓ Validación completada
```

---

### **Opción 2: CON Docker**

#### Requisitos:
- Docker instalado
- Docker Compose

#### Pasos:

1. **Construir la imagen:**
```bash
docker build -t etl-instrumentos .
```

2. **Ejecutar el contenedor:**
```bash
docker-compose up
```

3. **Acceder a Jupyter (si está configurado):**
```
http://localhost:8888
```

---

## 📖 Explicación Breve de Cada ETL

### **ETL 01: Pandas (Secuencial)**

**Arquitectura:** Single-threaded, todo en memoria

**Flujo:**
```
CSV → DataFrame Pandas → Transformaciones → SQLite
```

**Ventajas:**
- ✅ Fácil de entender y debuggear
- ✅ Perfecto para datasets pequeños-medianos (<1GB)
- ✅ No necesita configuración compleja

**Desventajas:**
- ❌ No es distribuido (un solo proceso)
- ❌ Limitado por la RAM disponible

**Tiempo estimado:** 1-2 segundos (con ~9,500 registros)

**Notebook:** `notebooks/01_pandas.ipynb`

---

### **ETL 02: PySpark (Distribuido)**

**Arquitectura:** Distribuida, lazy evaluation, DAG

**Flujo:**
```
CSV → RDD → DataFrame Spark → Transformaciones → SQLite
```

**Ventajas:**
- ✅ Distribuido (puede procesar TB de datos)
- ✅ Lazy evaluation (optimiza automáticamente)
- ✅ Escalable horizontalmente

**Desventajas:**
- ❌ Más complejo de configurar
- ❌ Overhead para datasets pequeños
- ❌ Requiere más memoria mínima

**Tiempo estimado:** 3-5 segundos (incluye inicio de JVM)

**Notebook:** `notebooks/02_pyspark.ipynb`

---

## 💾 Cómo se Cargaron los Datos en SQLite

### **¿Por qué SQLite?**
- ✅ Ligero (un solo archivo `.db`)
- ✅ No requiere servidor
- ✅ Soporta SQL completo
- ✅ Perfecto para Data Warehouse pequeño-mediano

### **Proceso de Carga**

#### **Pandas:**
```python
from sqlalchemy import create_engine

db_path = 'warehouse/warehouse_pandas.db'
engine = create_engine(f'sqlite:///{db_path}')

# Guardar cada tabla
dim_instrument_type.to_sql('dim_instrument_type', engine, if_exists='replace', index=False)
dim_brand.to_sql('dim_brand', engine, if_exists='replace', index=False)
dim_store.to_sql('dim_store', engine, if_exists='replace', index=False)
fact_instruments.to_sql('fact_instruments', engine, if_exists='replace', index=False)
```

#### **PySpark:**
```python
from sqlalchemy import create_engine

db_path = 'warehouse/warehouse_pyspark.db'
engine = create_engine(f'sqlite:///{db_path}')

# Convertir a Pandas y guardar
dim_type.toPandas().to_sql('dim_instrument_type', engine, if_exists='replace', index=False)
fact_instruments.toPandas().to_sql('fact_instruments', engine, if_exists='replace', index=False)
```

### **Archivo .db Generado**
```
warehouse/warehouse_pandas.db (tamaño: ~5-10 MB)
├── dim_instrument_type     (83 registros)
├── dim_brand              (44 registros)
├── dim_store              (16 registros)
└── fact_instruments       (~9,500 registros)
```

---

## 🌟 Diagrama del Modelo Dimensional (Star Schema)

```
                    dim_instrument_type
                           │
                    ┌───────┼───────┐
                    │               │
                  name         family
                    │
                    ├─ id_instrument_type (PK)
                    ├─ name
                    ├─ family
                    └─ subcategory


    dim_brand                    fact_instruments                    dim_store
        │                               │                                │
        ├─ id_brand (FK) ←──────────────┼──────────────→ id_store (FK) ─┤ id_store (PK)
        │                               │                                ├─ store_name
        └─ brand                    ┌───┴────┐                          └─ country
                              id_instrument_type (FK)
                              id_brand (FK)
                              id_store (FK)
                              price_usd
                              price_category
                              condition_score
                              year_made
                              stock_units
                              sold_units
                              user_rating
```

### **Descripción de Tablas:**

#### **dim_instrument_type (Dimensión)**
| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id_instrument_type` | INT | Clave primaria |
| `name` | VARCHAR | Nombre del instrumento |
| `family` | VARCHAR | Familia (cuerda, viento, etc.) |
| `subcategory` | VARCHAR | Subcategoría |

#### **dim_brand (Dimensión)**
| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id_brand` | INT | Clave primaria |
| `brand` | VARCHAR | Nombre de la marca |

#### **dim_store (Dimensión)**
| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id_store` | INT | Clave primaria |
| `store_name` | VARCHAR | Nombre de la tienda |
| `country` | VARCHAR | País |

#### **fact_instruments (Hechos)**
| Columna | Tipo | Descripción |
|---------|------|-------------|
| `id_instrument` | INT | Clave primaria |
| `id_instrument_type` | INT | FK a dim_instrument_type |
| `id_brand` | INT | FK a dim_brand |
| `id_store` | INT | FK a dim_store |
| `price_usd` | FLOAT | Precio en USD |
| `price_category` | VARCHAR | Categoría de precio |
| `condition_score` | INT | Score 0-3 |
| `stock_units` | INT | Unidades en stock |
| `sold_units` | INT | Unidades vendidas |
| `user_rating` | FLOAT | Calificación de usuario |

---

## 🔍 Consultas y Queries que se Pueden Realizar

### **Query 1: Precio promedio por familia de instrumento**
```sql
SELECT 
    d.family,
    COUNT(*) as cantidad,
    ROUND(AVG(f.price_usd), 2) as precio_promedio,
    ROUND(MAX(f.price_usd), 2) as precio_maximo
FROM fact_instruments f
JOIN dim_instrument_type d ON f.id_instrument_type = d.id_instrument_type
GROUP BY d.family
ORDER BY precio_promedio DESC;
```

### **Query 2: Stock total por marca (Top 10)**
```sql
SELECT 
    b.brand,
    COUNT(*) as cantidad_instrumentos,
    SUM(f.stock_units) as stock_total,
    ROUND(AVG(f.user_rating), 2) as calificacion_promedio
FROM fact_instruments f
JOIN dim_brand b ON f.id_brand = b.id_brand
GROUP BY b.brand
ORDER BY stock_total DESC
LIMIT 10;
```

### **Query 3: Instrumentos vendidos por tienda**
```sql
SELECT 
    s.store_name,
    s.country,
    COUNT(*) as total_instrumentos,
    SUM(f.sold_units) as unidades_vendidas,
    ROUND(AVG(f.price_usd), 2) as precio_promedio
FROM fact_instruments f
JOIN dim_store s ON f.id_store = s.id_store
GROUP BY s.store_name, s.country
ORDER BY unidades_vendidas DESC;
```

### **Query 4: Distribución por categoría de precio**
```sql
SELECT 
    price_category,
    COUNT(*) as cantidad,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM fact_instruments), 2) as porcentaje
FROM fact_instruments
GROUP BY price_category
ORDER BY cantidad DESC;
```

### **Query 5: Instrumentos con mejor calificación**
```sql
SELECT 
    d.name,
    b.brand,
    f.price_usd,
    f.user_rating,
    f.popularity_score
FROM fact_instruments f
JOIN dim_instrument_type d ON f.id_instrument_type = d.id_instrument_type
JOIN dim_brand b ON f.id_brand = b.id_brand
WHERE f.user_rating > 4.5
ORDER BY f.user_rating DESC
LIMIT 20;
```

### **Ejecutar queries desde Python:**

```python
import pandas as pd
from sqlalchemy import create_engine

# Conectar a la BD
engine = create_engine('sqlite:///warehouse/warehouse_pandas.db')

# Ejecutar query
query = "SELECT * FROM fact_instruments LIMIT 10"
df_result = pd.read_sql(query, engine)
print(df_result)
```

---

## 🎓 Conclusiones / Aprendizajes

### **Conceptos Aprendidos**

#### **1. ETL (Extracción, Transformación, Carga)**
- ✅ No es solo cargar datos, sino prepararlos para análisis
- ✅ La limpieza es el 80% del trabajo
- ✅ Las transformaciones agregan valor

#### **2. Data Warehouse vs Base de Datos Operacional**
- **OLTP (Base de datos operacional):** Optimizada para escrituras frecuentes
- **OLAP (Data Warehouse):** Optimizada para lecturas analíticas complejas

#### **3. Star Schema (Modelo Dimensional)**
- ✅ Tabla de hechos central + dimensiones
- ✅ Más rápido para queries analíticas
- ✅ Más fácil de entender

#### **4. Pandas vs PySpark**

| Aspecto | Pandas | PySpark |
|---------|--------|---------|
| **Escalabilidad** | ❌ Limitada | ✅ Distribuida |
| **Curva aprendizaje** | ✅ Fácil | ❌ Compleja |
| **Velocidad (pequeño)** | ✅ Rápido | ❌ Lento |
| **Velocidad (grande)** | ❌ Lento | ✅ Muy rápido |
| **Mejor para** | Análisis exploratorio | Producción |

#### **5. SQLite**
- ✅ Perfecto para prototipos y proyectos pequeños
- ✅ Sin administración (no requiere servidor)
- ✅ Transacciones ACID completas
- ⚠️ No es para aplicaciones muy pesadas

### **Aprendizajes Prácticos**

1. **Limpieza de datos:** 
   - Detectar y manejar nulos, duplicados, valores problemáticos
   - Normalizar tipos de datos

2. **Transformaciones:**
   - Crear columnas derivadas para análisis
   - Categorizar datos continuos

3. **Diseño de Data Warehouse:**
   - Separar dimensiones de hechos
   - Usar claves primarias y foráneas
   - Desnormalizar para queries rápidas

4. **SQL Analítico:**
   - JOINs entre múltiples tablas
   - GROUP BY y agregaciones
   - ORDER BY y LIMIT para resultados

5. **Comparación de Frameworks:**
   - Pandas: mejor para exploración y datasets pequeños
   - PySpark: mejor para producción y datos distribuidos

---
