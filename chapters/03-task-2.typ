#import "/style.typ": note

= Task 2

#note[
  max 4 pages. high level overview of the microservices architecture:
  - responsibilities and boundaries of the services
  - how the services communicate and the flows between them
  - data management, which service owns what data
  - how the services are deployed

  then how it affects scalability, maintainability, deployment flexibility or
  other relevant stuff. both benefits and costs. diagrams where possible, fx
  services and communication flows
]

Instead of running everything in one backend process, the application gets split
into services that still run together with the React frontend and PostgreSQL on
Docker Compose. Each service has its own `main()` and `Dockerfile`, so it can
build and run as an independent process, while the `storage` module holds the
shared models, generated jOOQ classes, and database types across the backend.

The backend is split into 5 services, and the *gateway*. Like the monolith, the
*gateway* runs Ktor to handle the REST routing for authentication, as well as
the `/graphql` endpoint and WebSocket connection. However, instead of calling
the code directly in the same app like the monolith did, the gateway talks to
the separate services over gRPC.

*Accounts* runs as a gRPC service at port `50051`, and handles registration,
password hashing, login, session tokens, Google identity upserts, and user
profiles.

*Catalog* runs as a gRPC service at port `50052`, and handles the categories and
listings, including listing creation, editing, revision history, filtering, and
distance calculation.

*Messaging* runs as a gRPC service at port `50053`, and handles conversations,
read state, and transaction reviews.

*Recommendations* runs as a gRPC service at port `50054`, and handles recording
interactions and returning recommended listings.

*Images* runs as its own Ktor HTTP service at port `8081`, and handles uploaded
and saved images.

*Database-init* runs the Flyway migrations on startup, and optionally seeds demo
data.

The React frontend still communicates with the backend through Nginx and uses
the `/graphql` endpoint for most requests. As an example, sending a message
follows a similar format to task 1, with an added gRPC layer. The frontend sends
a GraphQL mutation to `/graphql`, the *gateway* calls the *Messaging* gRPC
service to store the message in PostgreSQL, and then the gateway sends it to the
`MessageBus`, so subscriptions receive it over WebSockets without the need for
reloading a page.

Dividing into services opens up for building, restarting, and scaling services
independently. It also provides clear boundaries for the code. The consequence
of splitting the services is more boilerplate setup points (e.g multiple
`main()` files and `Dockerfile`s), more moving parts, and the gRPC overhead
between the *gateway* and services. And because all services still share the
same database and `storage` module, they aren't completely uncoupled.
