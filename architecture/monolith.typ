#import "shared.typ": component, link, sequence, topology

#let monolith-runtime() = topology(
  component((0, 0), [Browser], detail: [React SPA]),
  component((0, 1), [frontend], detail: [Nginx - 3000 → 80]),
  component((0, 2), [app], detail: [Single Kotlin/Ktor process - 8080]),
  component((-1, 3), [db], detail: [PostgreSQL/PostGIS - TCP 5432]),
  component((1, 3), [images volume], detail: [/app/images]),
  component((-1, 4), [pgdata volume], detail: [/var/lib/postgresql]),
  link((0, 0), (0, 1), label: [HTTP / WebSocket], marks: "<|-|>"),
  link((0, 1), (0, 2), label: [API, auth, GraphQL, images], marks: "<|-|>"),
  link((0, 2), (-1, 3), label: [JDBC], marks: "<|-|>"),
  link((0, 2), (1, 3), label: [Filesystem], marks: "<|-|>"),
  link((-1, 3), (-1, 4), marks: "<|-|>"),
)

#let monolith-graphql() = topology(
  component((-1, 0), [Ktor HTTP routes], detail: [POST /graphql]),
  component((1, 0), [Ktor WebSocket], detail: [graphql-transport-ws]),
  component((0, 1), [GraphQL Java], detail: [Resolvers and batched lookups]),
  component((-1, 2), [Authentication and sessions], detail: [Signed APP_SESSION
    cookie]),
  component((0, 2), [Repositories], detail: [Users, listings, categories,\ chat,
    recommendations]),
  component((1, 2), [In-process buses], detail: [MessageBus and ListingBus]),
  component((0, 3), [Shared database access], detail: [HikariCP, JDBC and
    jOOQ]),
  link((-1, 0), (0, 1)),
  link((1, 0), (0, 1)),
  link((1, 0), (-1, 2), bend: -42deg),
  link((0, 1), (-1, 2), marks: "<|-|>"),
  link((0, 1), (0, 2)),
  link((0, 1), (1, 2), marks: "<|-|>"),
  link((-1, 2), (0, 3)),
  link((0, 2), (0, 3)),
)

#let monolith-startup() = sequence(
  (("db", "db"), ("app", "app"), ("nginx", "frontend")),
  (
    ("db", "app", "DB healthy (pg_isready)", false),
    ("app", "db", "Apply Flyway migrations", false),
    ("app", "db", "Seed if DEMO_DATA=true", false),
    ("app", "app", "Start HTTP listener", false),
    ("app", "nginx", "App healthy (/api/hello)", false),
    ("nginx", "nginx", "Probe GET /", false),
  ),
)

#let monolith-images() = sequence(
  (
    ("client", "Browser"),
    ("proxy", "Nginx"),
    ("app", "Ktor"),
    ("volume", "images"),
  ),
  (
    ("client", "proxy", "Multipart POST", false),
    ("proxy", "app", "POST /images/{folder}", false),
    ("app", "volume", "Write via FileSystemImageStore", false),
    ("app", "proxy", "JSON paths", true),
    ("proxy", "client", "JSON paths", true),
    ("client", "proxy", "GET image", false),
    ("proxy", "app", "GET /images/{folder}/{name}", false),
    ("app", "volume", "Read stored file", false),
    ("app", "proxy", "Image bytes", true),
    ("proxy", "client", "Image bytes", true),
  ),
)

#let monolith-http() = topology(
  component((0, 0), [frontend], detail: [Nginx]),
  component((0, 1), [Ktor HTTP routes]),
  component((-1, 2), [Authentication], detail: [Registration, login,\ logout and
    Google OAuth]),
  component((0, 2), [Health response]),
  component((1, 2), [GraphQL Java]),
  link((0, 0), (0, 1), label: [HTTP], marks: "<|-|>"),
  link((0, 1), (-1, 2), label: [/api/auth, /api/me, /auth]),
  link((0, 1), (0, 2), label: [/api/hello]),
  link((0, 1), (1, 2), label: [POST /graphql]),
)
