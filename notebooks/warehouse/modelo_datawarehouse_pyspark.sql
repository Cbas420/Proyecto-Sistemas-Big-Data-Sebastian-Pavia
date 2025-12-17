-- ==================================================================================
-- DATA WAREHOUSE - ESQUEMA DIMENSIONAL (STAR SCHEMA)
-- Generado con PySpark ETL
-- ==================================================================================
-- 
-- Arquitectura: Modelo Dimensional en Estrella
-- - 1 Tabla de Hechos (fact_instruments)
-- - 3 Tablas de Dimensiones (dim_instrument_type, dim_brand, dim_store)
-- 
-- ==================================================================================

-- Tabla de Dimensión: Tipos de Instrumentos
-- Contiene información sobre los tipos, familias y subcategorías de instrumentos
CREATE TABLE dim_instrument_type (
    id_instrument_type INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    family TEXT,
    subcategory TEXT
);

-- Tabla de Dimensión: Marcas
-- Catálogo único de marcas de instrumentos
CREATE TABLE dim_brand (
    id_brand INTEGER PRIMARY KEY,
    brand TEXT NOT NULL UNIQUE
);

-- Tabla de Dimensión: Tiendas
-- Información de las tiendas donde se venden los instrumentos
CREATE TABLE dim_store (
    id_store INTEGER PRIMARY KEY,
    store_name TEXT NOT NULL,
    country TEXT
);

-- Tabla de Hechos: Instrumentos
-- Hechos de venta y características de cada instrumento
CREATE TABLE fact_instruments (
    id_instrument TEXT PRIMARY KEY,
    id_instrument_type INTEGER NOT NULL,
    id_brand INTEGER NOT NULL,
    id_store INTEGER NOT NULL,
    price_usd REAL,
    price_normalized REAL,
    price_category TEXT,
    weight_kg REAL,
    condition_score INTEGER,
    is_acoustic INTEGER,
    is_amplified INTEGER,
    year_made INTEGER,
    stock_units INTEGER,
    sold_units INTEGER,
    popularity_score REAL,
    user_rating REAL,
    
    -- Claves foráneas para integridad referencial
    FOREIGN KEY (id_instrument_type) REFERENCES dim_instrument_type(id_instrument_type),
    FOREIGN KEY (id_brand) REFERENCES dim_brand(id_brand),
    FOREIGN KEY (id_store) REFERENCES dim_store(id_store)
);

-- Índices para mejorar rendimiento de consultas
CREATE INDEX idx_fact_instrument_type ON fact_instruments(id_instrument_type);
CREATE INDEX idx_fact_brand ON fact_instruments(id_brand);
CREATE INDEX idx_fact_store ON fact_instruments(id_store);
CREATE INDEX idx_fact_price ON fact_instruments(price_usd);
CREATE INDEX idx_fact_category ON fact_instruments(price_category);
