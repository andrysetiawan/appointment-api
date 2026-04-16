# README
# APPOINTMENT BACKEND API

### Tech Stack
* Ruby on Rails (API mode)
* MongoDB 7
* Redis 7
* Docker & Docker Compose

### How to setup
* Copy .env.example to .env
* Build and run application : docker compose up --build

### API Desc
* Endpoint POST `/appointments`
* Handled race conditions / double submission use : 
    1. Use Transaction + Atomic Overlap Check
    2. Redis Distributed Lock
    3. Idempotency Key
* Handled overlapping appointment using with query overlap and Redis Distributed Lock
* Handled some error conditions