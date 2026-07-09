🚀 Book Management API (Oracle & Spring Boot)
This project is a robust Book Management API developed using Spring Boot and Oracle Database, optimized with PL/SQL procedures for high-performance data processing.

🛠️ Tech Stack
Backend: Java, Spring Boot, Spring Data JDBC

Database: Oracle Database (Containerized with Docker)

API Testing: Postman

Database Migration: Flyway

Architecture: PL/SQL Stored Procedures

📦 Key Features
High-Performance Data Processing: Custom PL/SQL IMPORT mechanism that parses raw text strings directly at the database level.

Robust Error Handling: Implemented ROLLBACK/COMMIT blocks within PL/SQL to ensure data integrity during import operations.

RESTful API Integration: Efficient endpoint management for listing books and bulk data entry.

Automated Migrations: Database schema management handled via Flyway for consistency across environments.

⚙️ How to Run
Start Database:
Ensure the Oracle database container is running.

Bash
docker start <container_name>
Launch Application:
Run the Spring Boot application via your IDE (IntelliJ IDEA recommended).

API Testing:
Send a POST request to /api/books/import using the following raw text format in Postman:
Author|Publisher|Title;Author2|Publisher2|Title2

📊 Architectural Flow
The project establishes a secure and efficient communication bridge between the application layer and the database layer by offloading complex parsing logic to PL/SQL