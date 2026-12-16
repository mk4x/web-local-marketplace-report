#import "/style.typ": note
#import "/architecture/microservices.typ": micro-build, micro-services

= Transition and Reflection

This chapter covers design choices made during the development and transition of
both the monolith and the microservices.

== How and why we split it

The monolith is already split based on what the packages do, so the split is
mostly based on those borders. The user and auth packages became the accounts
service. Listing and category became the catalog service. The chat became the
messaging service and the recommendation and image packages got their own
services as well.

The first iteration we did had more services and each of them had their own
database. This was due to a misunderstanding of the project requirements, as we
thought each service had to have its own DB. This led to a very coupled split
where auth, user and listings were three different services. Auth needed user
data and listings also needed user data, which meant many more network calls for
no real gain. From a business perspective, it also makes a lot more sense to put
auth and users together in one service. After having it cleared up, the split
ended on one large shared DB that all services used. We also renamed the
services to accounts (users + auth), messaging (chat), catalog (category +
listings), recommendations and images.

The graphql package is the gateway. It holds the same schema on `/graphql` and
the WebSocket, but instead of calling the packages directly, it calls the
services over gRPC, which led to not having to change the frontend at all, since
it still talks to `/graphql` through Nginx.

== Tradeoffs and design rationale

The biggest tradeoff is the shared database. Our data is very connected: a
listing belongs to a user, a conversation points to a listing, a buyer and a
seller, and the recommendations rank the listings based on what the user has
seen before. With a DB per service, this would mean a surplus of network calls.
Had it been done, the services would need another way to get each other's data,
e.g. synchronous API calls, API composition in the gateway, or copies kept in
sync with a message broker or change data capture. All of these add calls or
moving parts on top of what the single join already does.

This is a pragmatic choice for a project of our size, not a better design.
Sharing the database gives up several of the main benefits of microservices. The
services no longer own and hide their data, so they cannot change their own
tables freely. A schema change can force several services to be deployed
together. A problem in the database hits every service, and all services have to
use PostgreSQL. As @fig-shared-db shows, every domain service reads and writes
the same database, so in practice our system is closer to a distributed monolith
than to microservices.

#figure(
  micro-services(),
  caption: [Domain services and shared storage],
) <fig-shared-db>

The cost is coupling. Should we change the listings table, it might break the
messaging service even though its code did not change. We expect this to happen
less often than the extra calls and latency the per-DB design would add, but we
have not measured it.

We also chose gRPC for the calls between the gateway and the services. Each
service has a proto file that describes its calls, and the Kotlin code is then
generated from it @grpc. The proto files also work as a typed contract between
the gateway and the services, so a changed message appears as a compile error
instead of an error at runtime, and the messages are sent as compact binary data
instead of JSON. The cost is that the messages are not human readable when
debugging, the code generation needs extra build tooling, and the proto files
have to be kept up to date on both sides. REST is still used for login, register
and the image uploads called directly by the browser, but between the gateway
and the services it is all gRPC.

Only the gateway will call the services and the services never call each other,
giving low coupling on that point. However, they are still coupled indirectly
through the shared database (@fig-shared-db).

One challenge we faced was the database code. We use jOOQ, which generates the
classes from the schema, and every service needs them. We ended up putting this
code in a shared module that each service uses, so there is a single source of
truth (@fig-build). This shared module is another sign of the distributed
monolith, since every service has to be rebuilt when the schema changes.

#figure(
  micro-build(),
  caption: [Packaged Gradle dependencies],
) <fig-build>

== Architectural quality

Each service has its own container and Dockerfile, and can be started and
stopped on its own, given that the database and db-init are up.

The split allows more scaling. Unlike the monolith, where horizontal scaling
means running more copies of the whole application, we can now scale single
services like catalog and recommendations on their own. But we do have some
limits as well. Should we scale the gateway, the live updates live in the memory
of a single gateway, so a user connected to another gateway instance would not
see them. Also, having only a single database bottlenecks everything.

We still enjoy that the services each have their own job and that it is easy to
find where a feature lives. However, a schema change has to be checked against
all the services that read that table.

== Future improvements

The first would be replacing the in memory buses with a message broker like
Redis, so we can run more than one gateway.

Cap'n Proto @capnproto was also considered instead of gRPC with protobuf, mostly
because it has sum types. It is also faster, since its messages have the same
layout in memory as on the wire, so there is no encode or decode step. We went
with gRPC because it has much better support for Kotlin, but if the calls
between the gateway and the services ever became the bottleneck, Cap'n Proto
would be worth trying.
