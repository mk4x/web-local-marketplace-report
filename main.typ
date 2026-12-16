// rules from the project description:
// - max 12 a4 pages, its a limit not a target. appendix doesnt count
// - text min 10pt, in english, handed in as report.pdf
// - has to be readable printed in greyscale, so no dark backgrounds in code,
//   diagrams or screenshots
#import "style.typ": report

#show: report

#include "chapters/front-page.typ"

#outline(title: [Table of Contents], depth: 2, indent: 1.2em)
#pagebreak()

#include "chapters/01-application.typ"
#include "chapters/02-task-1.typ"
#include "chapters/03-task-2.typ"
#include "chapters/04-transition-and-reflection.typ"
#bibliography("refs.yml")

= Appendix

#figure(
  rotate(90deg, reflow: true, image(
    "pings/monoarch.webp",
    width: 22cm,
    height: 16.6cm,
    fit: "contain",
    alt: "Monolith architecture diagram",
  )),
  caption: [Monolith architecture],
)

#pagebreak()

#figure(
  rotate(90deg, reflow: true, image(
    "pings/microarch.webp",
    width: 22cm,
    height: 16.6cm,
    fit: "contain",
    alt: "Microservice architecture diagram",
  )),
  caption: [Microservice architecture],
)
