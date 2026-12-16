#import "shared.typ": component, link, sequence, topology

#let micro-runtime() = topology(
  component((0, 0), [Browser], detail: [React SPA]),
  component((0, 1), [frontend], detail: [Nginx - 3000 → 80]),
  component((-1, 2), [app], detail: [Ktor gateway - 8080]),
  component((1, 2), [images], detail: [Ktor image service - 8081]),
  component((-1, 3), [Domain services], detail: [Accounts, catalog, messaging,\
    recommendations]),
  component((0, 3), [db-init], detail: [Flyway and\ optional demo seed]),
  component((1, 3), [images volume]),
  component((-1, 4), [db], detail: [PostgreSQL/PostGIS - TCP 5432]),
  component((-1, 5), [pgdata volume]),
  link((0, 0), (0, 1), label: [HTTP / WebSocket], marks: "<|-|>"),
  link((0, 1), (-1, 2), label: [API, auth, GraphQL], marks: "<|-|>"),
  link((0, 1), (1, 2), label: [`/images/*`], marks: "<|-|>"),
  link((-1, 2), (-1, 3), label: [gRPC]),
  link((1, 2), (1, 3), marks: "<|-|>"),
  link((-1, 3), (-1, 4), label: [JDBC], marks: "<|-|>"),
  link((0, 3), (-1, 4)),
  link((0, 3), (1, 3)),
  link((-1, 4), (-1, 5), marks: "<|-|>"),
)

#let micro-services() = topology(
  component((1.5, 0), [Ktor gateway], detail: [Unary gRPC - Protobuf over
    plaintext HTTP/2]),
  component((0, 1), [accounts - 50051], detail: [Profiles, credentials,\
    identities, sessions]),
  component((1, 1), [catalog - 50052], detail: [Categories, listings,\
    search, revisions]),
  component((2, 1), [messaging - 50053], detail: [Conversations, messages,\
    read receipts, reviews]),
  component((3, 1), [recommendations - 50054], detail: [Interaction tracking\
    and ranking]),
  component((1.5, 2), [Shared PostgreSQL/PostGIS], detail: [JDBC - PostgreSQL
    wire protocol]),
  ..(0, 1, 2, 3).map(x => link((1.5, 0), (x, 1))),
  ..(0, 1, 2, 3).map(x => link((x, 1), (1.5, 2), marks: "<|-|>")),
)

#let micro-startup() = topology(
  component((-1, 0), [db], detail: [pg_isready]),
  component((-1, 1), [db-init], detail: [Flyway and optional demo seed]),
  component((-1, 2), [Domain services], detail: [Accounts, catalog, messaging,\
    recommendations]),
  component((-1, 3), [app], detail: [GET /api/hello]),
  component((1, 3), [images], detail: [GET /health]),
  component((0, 4), [frontend], detail: [GET /]),
  link((-1, 0), (-1, 1), label: [Healthy]),
  link((-1, 1), (-1, 2), label: [Exited successfully]),
  link((-1, 2), (-1, 3), label: [Started]),
  link((-1, 3), (0, 4), label: [Healthy]),
  link((1, 3), (0, 4), label: [Healthy]),
)

#let micro-build() = topology(
  component((0, 0), [database-init]),
  component((0, 1), [Domain services], detail: [Accounts, catalog, messaging,\
    recommendations]),
  component((0, 2), [gateway]),
  component((1, 1), [images]),
  component((-1, 1), [services:storage], detail: [Flyway, jOOQ, database
    helpers,\ shared models]),
  component((-1, 3), [services:contracts], detail: [Protobuf and gRPC stubs]),
  link((0, 0), (-1, 1)),
  link((0, 0), (0, 1), label: [Demo seed]),
  link((0, 0), (1, 1), label: [Image store]),
  link((0, 1), (-1, 1)),
  link((0, 1), (-1, 3)),
  link((0, 2), (-1, 1)),
  link((0, 2), (-1, 3)),
  link((-1, 1), (-1, 3), label: [Model mappings]),
)

#let micro-send-message() = sequence(
  (
    ("client", "Browser"),
    ("app", "Gateway"),
    ("chat", "Messaging"),
    ("db", "PostgreSQL"),
  ),
  (
    ("client", "app", "sendMessage via Nginx", false),
    ("app", "chat", "gRPC SendMessage", false),
    ("chat", "db", "Persist message", false),
    ("db", "chat", "Result", true),
    ("chat", "app", "Message", true),
    ("app", "app", "Publish in-process event", false),
    ("app", "client", "messageAdded via WebSocket", false),
  ),
)
