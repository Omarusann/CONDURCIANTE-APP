# Imagen base con Flutter
FROM ghcr.io/cirruslabs/flutter:3.35.5

# Instalar Python y dependencias
RUN apt-get update && \
    apt-get install -y python3 python3-pip python3-venv libmysqlclient-dev \
                       build-essential default-libmysqlclient-dev pkg-config && \
    rm -rf /var/lib/apt/lists/*

# Crear directorio de trabajo
WORKDIR /app

# Crear ambiente virtual
RUN python3 -m venv /app/venv
RUN /app/venv/bin/pip install --upgrade pip

# Copiar e instalar requirements generales (si existen)
COPY requirements.txt /app/
RUN /app/venv/bin/pip install --no-cache-dir --break-system-packages -r /app/requirements.txt

# Copiar e instalar requirements del backend
COPY condurcianteBack/requirements.txt /app/condurcianteBack/
RUN /app/venv/bin/pip install --no-cache-dir -r /app/condurcianteBack/requirements.txt

# Copiar todo el backend y frontend
COPY condurcianteBack /app/condurcianteBack
COPY condurciantefront /app/condurciantefront

# Compilar Flutter frontend para web
WORKDIR /app/condurciantefront
RUN flutter pub get && flutter build web

# Volver al backend
WORKDIR /app/condurcianteBack

# Exponer puerto de Django
EXPOSE 8000

# Ejecutar servidor Django con virtualenv
CMD ["/app/venv/bin/python", "manage.py", "runserver", "0.0.0.0:8000"]
