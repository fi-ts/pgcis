// we define a  couple of vars pre-filled with template  vars in order
// to avoid repetitions

#let date = [ {{ .Config.Date }} ]
#let user = [ {{ .Config.User }} ]


// general page style, landscape format with minimal margins
#set page(
    paper: "a4",
    flipped: true, // == landscape
    margin: (x: 0.3cm, y: 0.8cm),
    header: align(right, text(10pt)[
      *CIS Benchmark PostgreSQL Assessment*
    ]),
    numbering: "~ 1/1 ~", // sets page number in footer
)

// Header numbering style  
#set heading(numbering: "1.")


// function colored() colorizes text 
#let colored(body) = {
    let color = "85ff9b" // default light green

    if body == "failed" {
        //color = "fc6571"
        color = "fc8c00"
    }

    if body == "not applicable" {
        color = "a9a9a9"
    }

    box(fill: rgb(color), outset: 4pt, radius: 2pt)[#body]
}


// This one looks the most promising,  we include the font, there's no
// need to install it manually.
// Otherwise do: apt install fonts-liberation
#set text(font: "Liberation Sans")

// if not found stick with the builtin font though
#set text(fallback: true)







// Document Body /////////////////////////////////////



// we place the  info on the first  page into a grid,  which itself is
// placed into a #place to avoid the grid to span the whole document.
#place(
  top + center,
  float: true,
  scope: "parent",
  clearance: 2em
)[

  #align(left)[
      = CIS Benchmark PostgreSQL Assessment
  ]

   #grid(
     columns: (1fr, 1fr),

     // left column, contains the overview block
     align(left)[
      #block(
          inset: 10pt
      )[
          == Assessment Details
 
          #table(
              columns: (25%, 65%),
              stroke: none,
              align: (left, right),
              [*Operator*], [#user],
              [*Date*], [#date],
{{ range .Config.EnvVars }}
{{ if and (ne .Variable "master") (ne .Variable "ExitDisabled") }}
//"
              [*{{ .Variable }}*], [{{ .Value }}],
{{ end }}
{{ end }}
          )
      ]
     ],

     // right column, contains more details
     align(left)[
         #v(1em)

         == Meta

         #table(
             columns: (auto, auto),
             stroke: none,
             align: (left, right),
             [*Summary Result*], [#colored("{{ .Worker.Runner.Result }}")],
             [*Degree of fulfilment*], [{{ .Worker.Runner.ResultPercent }}]
         )
         
         // distance the tool note from the change data
         #v(3em)

         #text(fill: rgb("545454"))[This CIS Assessment was generated.]

         #table(
             columns: (auto, auto),
             stroke: none,
             align: (left, right),
             [*Generator*],
             [
                 #underline[
                     #text(fill: blue)[
                         #link("https://github.com/fi-ts/nachweis/")[nachweis]
                     ]
                 ]
             ],
             [*Version*], [{{ .Version }}]
         )
     ]
   )
]





== Assessment Outline

#block(
    inset: 10pt
)[
    #table(
        // adds alternating stripes 
        fill: (_, y) =>
          if calc.odd(y) { luma(240) }
          else { white },
        columns: (1fr, auto),
        align: (left, right),
        inset: 10pt,
        table.header(
            [*Verfication*], [*Result*],
        ),
        stroke: (x, y) => if y == 0 {
            (bottom: 0.7pt + black)
        },

// typst-ts-mode  syntax highlighting  bitches about  this part,  just
// keep it as is! This is valid golang template syntax, the typst mode
// is not aware of it.
{{ range .Worker.Runner.Collectors }}
    [{{.Data.Title}}], [#colored("{{.Data.Result}}")],
{{ end }}

  )
]

#pagebreak()

== Assessments

{{ range .Worker.Runner.Collectors }}

// this turns the whole section (heading  table + check content into a
// block, which is not breakable, that is it causes a pagebreak if the
// block doesn't fit the current page, unless the block is larger than
// one page.
#block(
    breakable: false
)[


#block(
    inset: 10pt
)[
    #table(
        columns: (1fr, auto),
        align: (left, right),
        inset: 10pt,
        stroke: (x, y) => if y == 0 {
            (bottom: 0.7pt + black)
        },

        [{{.Data.Title}}], [#colored("{{.Data.Result}}")],
    )
]

{{ if .Data.Image }}

// use a figure, looks more professional
#figure(
  image("{{ .Data.Image }}", width: 90%),
  caption: [ {{ .Data.Name }} ],
)

// Alternative:
// #box(image({{ .Data.Image }}))

{{ else }}

#block(
  fill: rgb("#c0c0c0"),
  outset: 0.1pt,
  inset: 5pt,
)[
```default
{{.Data.Output}}
{{ if not .Data.Success }}
{{.Data.ErrorString}}
{{ end }}
```
]

{{ end }}

]

{{ end }}
