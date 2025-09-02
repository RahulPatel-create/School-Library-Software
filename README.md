# School Library Software (Final Deployment Build)

Lightweight Spring Boot (2.5.3) library management app using JSP & JSTL. Tests and migrations removed for a minimal production artifact.

## Roles
Active runtime roles:
- STUDENT (self‑service only: browse, borrow/return, view/update own profile)
- STAFF (all management: books, users, reports)
- Static ADMIN (optional, not stored in DB) via separate login page

Static admin credentials (session only):
URL: `/admin-login`
Username: `adminUser`
Password: `Static@123`

## Authentication
Session-based; user info stored in `HttpSession` attributes (user, userRole, userName, userId). Static admin bypasses database.

## Database
MySQL (default) or H2 dev profile. Flyway disabled & migration scripts removed. Schema creation handled by Hibernate on first run (`ddl-auto` in `application.properties`).

To use dev H2 profile:
```
./gradlew bootRun --args='--spring.profiles.active=dev'
```

## Build
```
./gradlew clean build -x test
```
Produces runnable jar in `build/libs`.

## Run (MySQL default)
```
./gradlew bootRun
```
App: http://localhost:8080

## Creating Users
Use the Users management screen (STAFF or static ADMIN) to add new students or staff. Passwords saved hashed.

## Project Layout (trimmed)
```
src/main/java/... controller, entity, services, config
src/main/webapp/WEB-INF/jsp JSP views (includes admin-login.jsp)
src/main/resources application.properties, application-dev.properties
```

## Removed For Production Slimming
- All test sources & test dependencies
- Flyway migrations (`db/migration`) and Flyway dependency
- Unused Java time JSP tag library

## Hardening Suggestions (Future)
- Add proper persistent ADMIN role if needed (reintroduce migrations)
- Replace manual session checks with Spring Security JSP taglibs
- Add integration & unit tests in a separate branch
- Implement pagination & caching for large datasets

## License / Use
Internal deployment build. Add license details if distributing externally.

---
Static admin credentials should be changed (edit `AdminLoginController`) before production exposure.
