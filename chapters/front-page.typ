#import "/style.typ": blue, grey, keyval, navy

#page(header: none, footer: none)[
  #v(4.2cm)
  #align(center)[
    #text(9pt, fill: blue, weight: "bold", tracking: 2.5pt)[
      UNIVERSITY OF SOUTHERN DENMARK
    ] \
    #v(0.1cm)
    #text(10pt)[DM585 #h(1em) 2026]
    #v(1.1cm)
    #text(26pt, fill: navy, weight: "bold")[Distributed Web Application]
    #v(0.2cm)
    #text(14pt, fill: grey, style: "italic")[Local Marketplace]
    #v(0.1cm)
    #text(9.5pt, fill: grey, style: "italic")[
      Buy, sell and swap second-hand items locally
    ]
    #v(0.3cm)
    #line(length: 100%, stroke: 1pt + blue)
  ]
  #v(0.6cm)
  #keyval(
    ([Project title], [Local Marketplace]),
    ([Student names], [Marcus Olsen, Mark Johansen, Mikkel Thestrup]),
    ([Group name], [Gruppe 7]),
    ([Submission date], [#emph[\[17. December 2026\]]]),
  )
]
