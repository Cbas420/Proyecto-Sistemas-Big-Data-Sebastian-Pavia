# Base: Jupyter con PySpark y Python 3.11
FROM jupyter/pyspark-notebook:python-3.11

USER root

# Instalar dependencias del sistema
RUN apt-get update && apt-get install -y --no-install-recommends \
    sqlite3 \
    git \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER ${NB_UID}

# Instalar librerías Python necesarias para tu ETL
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# Directorio de trabajo dentro del contenedor
WORKDIR /home/proyecto/work

# Exponer puertos de Jupyter y Spark UI
EXPOSE 8888 4040

# Comando por defecto (Jupyter Lab)
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--NotebookApp.token=''", "--NotebookApp.password=''"]
