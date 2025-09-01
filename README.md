# Ebtkar Application

## 1. Dockerization of the Application

A multi-stage Dockerfile was created to containerize the Next.js application with Prisma:

- The builder stage installed dependencies, generated the Prisma client using `npx prisma generate`, and built the Next.js application with `npm run build`.
- The runner stage copied the build artifacts, Prisma client, and required dependencies into a lightweight runtime container. The application was started with `next start`.

This approach produced a clean, production-ready Docker image for the application.

---

## 2. Docker Compose Configuration

A `docker-compose.yml` file was prepared to orchestrate the services. It defined the following:

### MongoDB Service (db)
- Based on the `mongo:6` image.
- Configured to run with replica set support (`--replSet rs0 --bind_ip_all`).
- Exposed port 27017.
- Included a health check using `mongosh` to ensure the database was available before dependent services started.
- Used a named volume `db_data` to persist database data.

### Replica Set Initialization Service (mongo-setup)
- Depended on the MongoDB container being healthy.
- Contained a script to wait until the database was available, then execute `rs.initiate()` to configure the replica set.
- Waited until a PRIMARY node was available before exiting.

### Application Service (app)
- Built from the Dockerfile described in step 1.
- Connected to MongoDB through the environment variable `DATABASE_URL`, pointing to the `appdb` database and specifying the replica set (`mongodb://db:27017/appdb?replicaSet=rs0`).
- Depended on the successful completion of the `mongo-setup` service to ensure the replica set was initialized before application startup.
- Exposed port 3000 for web access.

---

## 3. How to Run and Test Locally

Follow these steps to launch the application:

### Prerequisites
- Install **Docker** and **Docker Compose** on your system.
- Clone this repository:
  ```bash
  git clone https://github.com/bahgat1911/ebtkar.git
  cd ebtkar
  then docker compose up --build


