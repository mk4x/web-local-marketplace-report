#import "@preview/fletcher:0.6.0" as fletcher: diagram, edge, node
#import "@preview/chronos:0.3.0" as chronos

#let component(at, name, detail: none) = node(
  at,
  if detail == none { strong(name) } else { [*#name* \ #detail] },
  fill: luma(95%),
  corner-radius: 4pt,
)

#let link(from, to, label: none, marks: "-|>", ..options) = edge(
  from,
  to,
  marks,
  ..if label == none { () } else { (label,) },
  ..options,
)

#let topology(..elements) = {
  set text(size: 9pt)
  align(center, diagram(
    spacing: (16pt, 23pt),
    node-stroke: 0.6pt + luma(45%),
    ..elements,
  ))
}

#let sequence(participants, messages) = {
  set text(size: 9pt)
  align(center, chronos.diagram({
    for (id, name) in participants {
      chronos._par(id, display-name: name)
    }
    for (from, to, label, reply) in messages {
      chronos._seq(from, to, comment: label, dashed: reply)
    }
  }))
}

#let google-oauth(backend: "app", accounts: none) = sequence(
  (
    ("browser", "Browser"),
    ("app", backend),
    ..if accounts == none { () } else { (("accounts", accounts),) },
    ("google", "Google OAuth"),
  ),
  (
    ("browser", "app", "GET /auth/login via Nginx", false),
    ("app", "browser", "Redirect to Google", true),
    ("browser", "google", "Authorize", false),
    ("google", "browser", "Redirect with code", true),
    ("browser", "app", "GET /auth/callback", false),
    ("app", "google", "Exchange code for token", false),
    ("app", "google", "Fetch UserInfo with bearer token", false),
    ..if accounts == none {
      (("app", "app", "Persist identity and session", false),)
    } else {
      (("app", "accounts", "gRPC UpsertGoogleIdentity", false),)
    },
    ("app", "browser", "Set signed APP_SESSION cookie", true),
  ),
)

#let frontend-development(images-port: 8080) = topology(
  component((0, 0), [Browser]),
  component((0, 1), [Vite dev server]),
  component((-1, 2), [app], detail: [localhost:8080]),
  ..if images-port == 8080 {
    (link((0, 1), (-1, 2), label: [/api, /auth, /graphql, /images]),)
  } else {
    (
      component((1, 2), [images], detail: [localhost:#images-port]),
      link((0, 1), (-1, 2), label: [/api, /auth, /graphql], marks: "<|-|>"),
      link((0, 1), (1, 2), label: [/images]),
    )
  },
  link((0, 0), (0, 1), label: [HTTP and WebSocket], marks: "<|-|>"),
)

#let external-dependencies(seed: [DemoData]) = topology(
  component((0, 0), [Browser], detail: [Maps JavaScript SDK]),
  component((1, 0), seed, detail: [DEMO_DATA=true]),
  component((0, 1), [Google Maps Platform], detail: [Maps, Places, geocoding]),
  component((1, 1), [Unsplash and Pravatar], detail: [Demo photos and avatars]),
  link((0, 0), (0, 1), label: [HTTPS], marks: "<|-|>"),
  link((1, 0), (1, 1), label: [HTTPS GET], marks: "<|-|>"),
)

#let subscription-events(backend: [GraphQL Java]) = topology(
  component((0, 1), backend),
  component((-1, 0), [Message and read events], detail: [startConversation,\
    sendMessage and markRead]),
  component((1, 0), [Listing creation events], detail: [createListing]),
  component((-1, 2), [Chat subscriptions], detail: [messageAdded,
    conversationRead]),
  component((1, 2), [Listing subscriptions], detail: [listingAdded and\
    recommendation refresh]),
  link((0, 1), (-1, 0), bend: 22deg),
  link((0, 1), (1, 0), bend: -22deg),
  link((-1, 0), (0, 1), bend: 22deg),
  link((1, 0), (0, 1), bend: -22deg),
  link((0, 1), (-1, 2)),
  link((0, 1), (1, 2)),
)
