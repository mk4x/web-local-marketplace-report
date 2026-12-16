#import "/style.typ": note

= Transition and Reflection

Here we will reflect on some design choices made during the development of both
the monolith and the microservices.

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
data and listings also needed user data, which meant a network call a lot of the
time for no real gain. Business wise, it also makes a lot more sense to put auth
and users together in one service. After having that cleared up, we ended on the
split that had one large shared DB that all services used. We also renamed the
services to accounts (users + auth), messaging (chat), catalog (category +
listings), recommendations and images.

The graphql package ended up becoming the gateway. It holds the same schema on
`/graphql` and the WebSocket, but instead of calling the packages directly, it
calls the services over gRPC. This led to not having to change the frontend at
all, since it still talks to `/graphql` through Nginx.

== Tradeoffs and design rationale

The biggest tradeoff is the shared database. Our data is very connected: a
listing belongs to a user, a conversation points to a listing, a buyer and a
seller, and the recommendations rank the listings based on what the user has
seen before. With a DB per service, this would mean a lot of calls over the
network for something rather trivial. Also, had it been done, we would need some
kind of message broker to keep copies of the data in sync, which is another
layer of complexity.

The cost is coupling. Should we change the listings table, it might break the
messaging service even though its code did not change. But this is rarer and
easier to handle than the many calls and the latency introduced by the per-DB
design.

We also chose gRPC for the calls between the gateway and the services. Each
service has a proto file that describes its calls, and the Kotlin code is then
generated from it, so it meant less code for us. By itself, it also sends the
messages as small binary data over HTTP/2 and can reuse one connection for many
calls, which plain REST with JSON would not have. REST is still used for login,
register and the image uploads called directly by the browser, but between the
gateway and the services it is all gRPC.

Only the gateway will call the services and the services never call each other,
giving low coupling on that point.

One challenge we faced was the database code. We use jOOQ, which generates the
classes from the schema, and every service needs them. We ended up putting this
code in a shared module that each service uses, so there is a single source of
truth.

== Architectural quality

Each service has its own container and Dockerfile, and can be started and
stopped on its own, given that the database and db-init are up.

Scaling is where the split pays off the most. Catalog and recommendations can be
scaled to more instances if needed, which was not possible in the monolith. But
we do have some limits as well. Should we scale the gateway, the live updates
live in the memory of a single gateway, so a user connected to another gateway
instance would not see them. Also, having only a single database bottlenecks
everything.

We still enjoy that the services each have their own job and that it is easy to
find where a feature lives. However, a schema change has to be checked against
all the services that read that table.

== Future improvements

The first would be replacing the in memory buses with a message broker like
Redis, so we can run more than one gateway.

We also looked at Cap'n Proto instead of gRPC with protobuf. We went with gRPC
because it has much better support for Kotlin, but if the calls between services
ever became the bottleneck, Cap'n Proto would be worth trying.
