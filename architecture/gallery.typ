#import "../style.typ": report
#import "monolith.typ": (
  monolith-graphql, monolith-http, monolith-images, monolith-runtime,
  monolith-startup,
)
#import "microservices.typ": (
  micro-build, micro-runtime, micro-send-message, micro-services, micro-startup,
)
#import "shared.typ": (
  external-dependencies, frontend-development, google-oauth,
  subscription-events,
)

#show: report

#let panel(body, caption: none) = block(width: 100%, breakable: false, figure(
  body,
  caption: caption,
))

= Monolithic architecture

#panel(monolith-runtime(), caption: [Docker Compose runtime])
#panel(monolith-graphql(), caption: [In-process GraphQL dependencies])
#panel(monolith-http(), caption: [Ktor HTTP dispatch])
#panel(subscription-events(), caption: [In-process subscription events])
#panel(monolith-startup(), caption: [Startup and health checks])
#panel(monolith-images(), caption: [Image upload and retrieval])
#panel(google-oauth(), caption: [Google sign-in])
#panel(external-dependencies(), caption: [Maps and demo assets])
#panel(frontend-development(), caption: [Local frontend development])

= Microservice architecture

#panel(micro-runtime(), caption: [Docker Compose runtime])
#panel(micro-services(), caption: [Domain services and shared storage])
#panel(micro-startup(), caption: [Compose startup dependencies])
#panel(micro-build(), caption: [Packaged Gradle dependencies])
#panel(micro-send-message(), caption: [Message persistence and subscription
  delivery])
#panel(google-oauth(backend: "Gateway", accounts: "Accounts"), caption: [Google
  sign-in])
#panel(subscription-events(backend: [Gateway]), caption: [Gateway subscription
  events])
#panel(external-dependencies(seed: [db-init]), caption: [Maps and demo assets])
#panel(frontend-development(images-port: 8081), caption: [Local frontend
  development])
