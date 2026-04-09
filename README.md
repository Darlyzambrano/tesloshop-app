# tesloshop-app

Documento **GFPI-F-135 V04**

## Título y objetivo

- Título: TesloShop App (Angular + NestJS + PostgreSQL) con Docker
- Objetivo: contenerizar el frontend y el backend con Dockerfiles multi-stage, orquestar los servicios con Docker Compose (red, volúmenes y variables de entorno) y validar el funcionamiento de punta a punta (frontend, API, base de datos y seed).

## Arquitectura

El proyecto se ejecuta con tres componentes principales orquestados con Docker Compose:

- Frontend (angular-tesloshop): aplicación Angular servida con Nginx.
- Backend (teslo-shop): API REST en NestJS.
- Base de datos (db): PostgreSQL 16.

Flujo general:

1. El navegador accede al frontend en `http://localhost:8080`.
2. Nginx sirve los archivos estáticos de Angular y reenvía `/api` al backend.
3. El backend procesa las solicitudes y se conecta a PostgreSQL en la red interna de Compose.



## Pasos de ejecución

1) Prerrequisitos

- Docker Desktop instalado y en ejecución.
- Docker Compose v2 disponible (docker compose version).

2) Configurar variables de entorno

Desde la raíz del repositorio:

powershell
copy .env.example .env


Editar .env y ajustar valores sensibles:

- POSTGRES_PASSWORD
- JWT_SECRET

3) Construir y levantar servicios

powershell
docker compose up --build -d


4) Verificar estado

powershell
docker compose ps


Se vió db, backend y frontend en estado Up.

5) Pruebas funcionales

- Frontend: `http://localhost:8080`
- API (backend directo): `http://localhost:3000/api/products?limit=2`
- API a través del frontend (proxy): `http://localhost:8080/api/products?limit=2`

6) Cargar datos de prueba (seed)

text
GET http://localhost:3000/api/seed


Luego validar productos:

text
GET http://localhost:3000/api/products?limit=5


```

## Explicación de servicios (docker-compose)

db

- Imagen: postgres:16-alpine.
- Persistencia en el volumen postgres_data.
- Comprobación de salud con pg_isready.
- Publicación del puerto configurable con POSTGRES_PUBLISH_PORT.

backend

- Construido desde ./teslo-shop.
- Ejecuta NestJS en el puerto interno 3000.
- Variables de conexión a la base de datos inyectadas por entorno.
- depends_on respecto a db con condición de servicio saludable.

frontend

- Construido desde ./angular-tesloshop.
- Sirve Angular con Nginx en el puerto interno 80.
- Expone un puerto configurable (FRONTEND_PUBLISH_PORT, sugerido 8080).
- Usa docker/nginx-frontend.conf para hacer proxy de /api al backend.



Video de sustentación

https://youtu.be/GAX_rV7o7Ro?si=WRO-b_FuMdeZnYQ6 