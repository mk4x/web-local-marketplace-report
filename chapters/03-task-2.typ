#import "/style.typ": note
#import "../architecture/microservices.typ": (
  micro-build, micro-runtime, micro-send-message, micro-services, micro-startup,
)

= Task 2
Instead of running everything in one backend process, the application gets split
into services that still run together with the React frontend and PostgreSQL on
Docker Compose (see @fig-micro-runtime). Each service has its own `main()` and
`Dockerfile`, so it can build and run as an independent process, while the
`storage` module holds the shared models, generated jOOQ classes, and database
types across the backend.

#figure(
  block(width: 100%, breakable: false, micro-runtime()),
  caption: [Microservice Docker Compose runtime],
) <fig-micro-runtime>


The backend is split into 5 services, and the *gateway*. Like the monolith, the
*gateway* runs Ktor to handle the REST routing for authentication, as well as
the `/graphql` endpoint and WebSocket connection. However, instead of calling
the code directly in the same app like the monolith did, the gateway talks to
the separate services over gRPC (see @fig-micro-services).

#figure(
  block(width: 100%, breakable: false, micro-services()),
  caption: [Domain services and shared storage],
) <fig-micro-services>

The React frontend still communicates with the backend through Nginx and uses
the `/graphql` endpoint for most requests. As an example, sending a message
follows a similar format to task 1, with an added gRPC layer (see
@fig-micro-message). The frontend sends a GraphQL mutation to `/graphql`, the
*gateway* calls the *Messaging* gRPC service to store the message in PostgreSQL,
and then the gateway sends it to the `MessageBus`, so subscriptions receive it
over WebSockets without the need for reloading a page:

#figure(
  block(width: 100%, breakable: false, micro-send-message()),
  caption: [Message persistence and subscription delivery],
) <fig-micro-message>

Dividing into services opens up for building, restarting, and scaling services
independently. It also provides clear boundaries for the code. The consequence
of splitting the services is more boilerplate setup points (e.g multiple
`main()` files and `Dockerfile`s), more moving parts, and the gRPC overhead
between the *gateway* and services. And because all services still share the
same database and `storage` module, they aren't completely uncoupled.
