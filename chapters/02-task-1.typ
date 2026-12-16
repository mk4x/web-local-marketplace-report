#import "/style.typ": note

= Task 1

The whole application as a monolith is based on a Kotlin backend, a React
frontend and PostgreSQL, and runs on Docker Compose.

#figure(
  image("/figures/monolith.png", width: 100%),
  caption: [The monolith with its frontend, backend and database.],
) <monolith>

The backend is split into multiple Kotlin packages based on what they do. There
is an auth package that handles login with username & password or Google and
sets the session cookie.

Then there is the user package that handles profiles, versions, and editing
them.

The listing package creates, edits and searches the listings. This package also
calculates distances between you and the listings themselves and handles the
filtering on the listings. Furthermore, the category package holds the category
tree that you filter by, so these two packages touch each other to a higher
degree.

The chat package holds the conversations and their messages, keeps track of
whether they are read and sorts them so the newest are shown first.

The recommendation package saves what you view and search for, and uses it to
show the listings you might like first.

Then there is the image package that saves and serves the pictures you upload
for listings and the profile.

Finally, there is the db package that connects to the database. `Application.kt`
uses this connection to run the Flyway migrations that make the tables when the
app starts.

The main package the frontend will speak to is the graphql package. It will call
the other previous packages and only send back what is asked for by the
frontend, which gives the frontend a lot of flexibility. It also holds the
WebSocket for the live updates on listing and conversations/messages. Login,
register, logout, Google sign-in and images have their own REST endpoints
instead, e.g. `/api/auth/login` and `/images/{folder}/{name}`. The frontend
reaches all of these through Nginx, which forwards the requests to Ktor.

The frontend has a similar split. Each file in `pages` is one screen of the app.
They use components to render repeated items, such as the header or listing
cards. These pages will not call the backend themselves, but use functions from
the `/api` folder that do it for them (to the `/graphql` or REST). The only
exceptions are the Google sign-in link and the pictures, which skip the `/api`
folder and go straight to Nginx.

An example of flow could be if you were to send a message to a seller that you
want to buy their listing: First, you press enter on the form and the message is
sent. The frontend sends a graphql mutation to `/graphql`, which then calls the
chat package that saves the message to the database. After that, the graphql
package will put the message on a message bus, which is a stream in memory that
the subscriptions listen on. The seller has the `messageAdded` subscription open
so the message will show up instantly in their chat with no reload of the page.
New listings also work the same way but with their own bus and subscription.

Everything runs as one process with one database. This makes it simple to build,
run and debug, since one package can just call another directly. The bad thing
is that every change means rebuilding and restarting the whole backend. Also we
cannot scale one part, like the chat, on its own. This is why we split the
application into services in Task 2.
