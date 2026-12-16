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

// NOTE: I haven't mentioned jOOQ, since it wasn't mentioned in task 1. Should I include info about it here tho?

// NOTE: I'm thinking using an example diagram is fine, instead of showing the whole process, and we instead reference to the appendix which has the full diagram. Agree?

Instead of running everything in one backend process, the application gets split into services that still run together with the React frontend and PostgreSQL on Docker Compose.
Each service has its own `main()` and `Dockerfile`, so it can build and run as an independent process, while the `storage` module holds the shared models and database types across the backend. 

The entry point for network traffic is the *gateway* service. Like the monolith, it runs Ktor to handle the REST routing for authentication, as well as the `/graphql` endpoint and WebSocket connection.
However, instead of calling the code directly in the same app like the monolith did, the gateway talks to the separate services over gRPC.

// NOTE: It kinda feels like like a tone shift to jump directly into naming them here, after the "intro", but i genuinely can't think of a better way to write it. Any ideas?
The backend logic is divided across these services:
*Accounts*, which runs as a gRPC service at port `50051`, and handles registration, password hashing, login, session tokens, Google identity upserts, and user profiles.
*Catalog*, which runs as a gRPC service at port `50052`, and handles the categories and listings, including listing creation, editing, revision history, filtering, and distance calculation. 
*Messaging*, which runs as a gRPC service at port `50053`, and handles conversations, read state, and transaction reviews.
*Recommendations*, which runs as a gRPC service at port `50054`, and handles recording interactions and returning recommended listings.
*Images*, which runs as its own Ktor HTTP service at port `8081`, and handles uploaded and saved images.
*Database-init*, which runs the Flyway migrations on startup, and optionally seeds demo data.

The React frontend still communicates with the backend through Nginx and uses the `/api/` endpoint for most requests. 
As an example, sending a message follows a similar format to task 1, with an added gRPC layer. 
The frontend sends a GraphQL mutation to the endpoint `/graphql`, the *gateway* calls the *Messaging* gRPC service to store the message in PostgreSQL, 
and then the gateway sends it to the `MessageBus`, so subscriptions recieve it over WebSockets without the need for reloading a page.

Dividing into services opens up for building, restarting, and scaling services independently. It also provides clear boundaries for data separation. 
The consequence of splitting the services is more /*NOTE: Is this fair to say, and should I use the word boilerplate in a proper report like this? ->*/boilerplate setup points (e.g multiple `main()` files and `Dockerfile`s), more moving parts, and the gRPC overhead between the *gateway* and services.
And because all services still share the same database and `storage` module, they aren't completely uncoupled.