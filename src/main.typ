#import "@preview/polylux:0.4.0": *

#show link: l => text(fill: blue.lighten(30%))[#l]

#let HANDOUT_MODE = true
#enable-handout-mode(HANDOUT_MODE)

#let SMALL_FONT = 14pt
#let principle_counter = counter("principle")
#principle_counter.update(1)

// colour configurations
#let SECONDARY_COLOR = rgb("#fafafa")
#let PRIMARY_COLOR = rgb("#be2b31")
#let TEXT_COLOR = black.lighten(13%)
#let TRANSPARENT = rgb(0,0,0,0)

#let SUBTITLE_FONT = "Adelphe Germinal"

// document general
#let location = "Astro Dev Group"
#let date = datetime(year: 2025, month: 9, day: 26)
#let datefmt = "[day] [month repr:long] [year]"

// utility functions
#let black(t, ..args) = text(weight: "black", t, ..args)
#let hl(t, ..args) = black(fill: PRIMARY_COLOR, ..args, t)

#let _setgrp(img, grp, display: true) = {
  let key = "id=\"" + grp + "\""
  let pos1 = img.split(key)
  if display {
    pos1.at(1) = pos1.at(1).replace("display:none", "display:inline", count: 1)
  } else {
    pos1.at(1) = pos1.at(1).replace("display:inline", "display:none", count: 1)
  }
  pos1.join(key)
}

#let cbox(b, width: 100%, fill: PRIMARY_COLOR) = block(
  inset: 15pt,
  radius: 3pt,
  width: width,
  fill: fill,
  text(fill: SECONDARY_COLOR, b),
)

#let setgrp(img, ..grps, display: true) = {
  grps
    .pos()
    .fold(
      img,
      (acc, grp) => {
        _setgrp(acc, grp, display: display)
      },
    )
}

#let animsvg(img, display_callback, ..frames) = {
  let _frame_wrapper(_img, hide: (), display: ()) = {
    setgrp((setgrp(_img, ..hide, display: false)), ..display, display: true)
  }
  if HANDOUT_MODE == true {
    let final_image = frames
      .pos()
      .fold(img, (im, args) => _frame_wrapper(im, ..args))
    display_callback(1, final_image)
  } else {
    let output = ()
    let current_image = img
    for args in frames.pos().enumerate() {
      let (i, frame) = args
      current_image = _frame_wrapper(
        current_image,
        ..frame,
      )
      let this = display_callback(i + 1, current_image)
      output.push(this)
    }
    output.join()
  }
}

#let only-last-handout(..blocks, fig: false, fig-num: 1) = {
  if HANDOUT_MODE == true {
    blocks.at(-1)
  } else {
    let output = ()
    context {
      counter(figure).update(fig-num)
      for blk in blocks.pos().enumerate() {
        let (i, b) = blk
        [
          #only(i + 1, b)
        ]
      }
    }
    output.join()
  }
}

// page configuration
#set par(leading: 8pt)
#set text(size: 20pt, font: "Atkinson Hyperlegible Next", fill: TEXT_COLOR)
#show raw.where(block: true): c => block(
  stroke: 1pt,
  inset: 7pt,
  radius: 1pt,
  fill: white,
  text(size: 12pt, c),
)

#let seperator = [#h(10pt)/#h(10pt)]
#set page(
  paper: "presentation-4-3",
  margin: (top: 0.4cm, left: 0.4cm, right: 0.4cm, bottom: 1.0cm),
  fill: SECONDARY_COLOR.darken(10%),
  footer: text(
    size: 12pt,
    [Fergus Baker #seperator CC BY-SA 4.0 #seperator #location #seperator #date.display(datefmt) #h(1fr) #toolbox.slide-number],
  ),
)

// functions for drawing slides
#let cline(width: 1fr) = box(
  baseline: -12pt,
  height: 7pt,
  width: width,
  fill: PRIMARY_COLOR,
)
#let titlefmt(t) = block(
  inset: 0pt,
  text(
    tracking: -2pt,
    weight: "bold",
    font: "Adelphe Germinal",
    size: 50pt,
    [#cline(width: 1cm) #t #cline()],
  ),
)

#let sl(
  body,
  title: none,
  footer: true,
  inset: 0.5cm,
  fill: SECONDARY_COLOR,
) = {
  let contents = [
    #if title != none [
      #titlefmt(title)
      #v(-inset + 0.2cm)
    ]
    #block(inset: inset, fill: fill, height: 1fr, width: 100%, body)
  ]

  if footer [
    #slide(contents)
  ] else [
    #set page(
      margin: 0.4cm,
      footer: none,
    )
    #slide(contents)
  ]
}

#let subtitle(t, size: 40pt) = context [
  #principle_counter.step()
  #set par(spacing: 0pt)
  #text(
    font: SUBTITLE_FONT,
    fill: PRIMARY_COLOR,
    size: size,
    weight: "black",
    [#t],
  )
  #v(-5pt)
]


// --------------- main body ----------------------------------------------- //

#let main_title = sl(footer: false, inset: 0.2cm)[
  // Keep the counter at zero for the main title slide
  #counter("logical-slide").update(0)
  #grid(
    columns: (17%, 1fr, 22%),
    column-gutter: 0.0cm,
    [
      #block(inset: 0.2cm, width: 100%, height: 100%)[
        #set align(center)
        #v(1fr)
        #block(height: 100%, width: 100%, fill: TEXT_COLOR)
      ]
    ],

    block(inset: 0.3cm)[
      // so that the title actually appears in the PDF afterwards
      #text(size: 1pt, fill: TRANSPARENT)[Lessons learned writing a PhD thesis
        from a tooling perspective.]
      #text(tracking: -2pt, size: 20pt)[
        #set align(left)
        #set par(spacing: 0pt, justify: true)
        #image("./assets/cover.svg", width: 100%)
      ]

      #v(1fr)
      #v(1cm)
      #text(
        fill: PRIMARY_COLOR,
      )[*Fergus Baker* <#link("fergus@cosroe.com")>]
      #v(-0.2cm)
      #set text(size: 16pt)
      #v(-0.2cm)
      #grid(
        columns: (50%, 1fr),
        [
          #location #h(1fr)\
          #date.display(datefmt)
          #v(1fr)
          #box(
            height: 1em,
            image("./assets/cc-by-sa.svg"),
          )

        ],
        [
          #set align(right)
          #set align(bottom)
          #image("assets/newcastle-bristol.svg", height: 1.5cm)
        ],
      )
      #v(0.5cm)
    ],
    [
      #block(inset: 0.2cm, width: 100%, height: 100%)[
        #set align(center)
        #v(1fr)
        #block(height: 100%, width: 100%, fill: TEXT_COLOR)
      ]
    ],
  )
]

#main_title

#sl(fill: PRIMARY_COLOR)[
  #set text(fill: SECONDARY_COLOR)
  #set align(center)
  #v(7cm)
  #text(weight: "black", size: 120pt)[Wins]
]

#sl(fill: PRIMARY_COLOR)[
  #set text(fill: SECONDARY_COLOR)
  #set align(center)
  #v(7cm)
  #text(weight: "black", size: 120pt)[Issues]
]

#sl(fill: PRIMARY_COLOR)[
  #set text(fill: SECONDARY_COLOR)
  #set align(center)
  #v(7cm)
  #text(weight: "black", size: 120pt)[News]
  (???)
]

#main_title

#sl(title: "Tooling perspective?")[
  #v(0.5cm)

  So many ways to skin a cat...
  #set text(size: 25pt)

  #uncover("2-")[
    #cbox[
      What do you use to *write*?
      - *Why*?
    ]
  ]


  #grid(
    columns: (50%, 1fr),
    column-gutter: 1cm,
    [
      #uncover("3-")[
        Probably #hl[Overleaf]? 🍃
        #image("assets/overleaf-example.png")
      ]
    ],
    [
      #uncover("4-")[

        #image("assets/texlive-example.png")
        #align(right)[
          Maybe #hl[TeXLive]? 🤔 \
          Likely #hl[VS Cod(e|ium)]? 🪟
        ]
      ]
    ],
  )

  #uncover("5-")[
    #place(bottom + right, move(dx: -2cm, dy: -8cm, rotate(90deg, text(
      size: 50pt,
      weight: "black",
      ":~)",
    ))))

  ]

  #uncover("6-")[

    #place(bottom + right, move(dx: -21cm, dy: -5cm, rotate(90deg, text(
      size: 50pt,
      weight: "black",
      ":~/",
    ))))
  ]
]

#sl(title: "Software as a service")[
  #uncover("2-")[
    Also known as #hl[SaaS] is a cloud computing model
    - Basically anytime you run an #hl[application] or #hl[program] in a browser
    - Has pros and cons
  ]

  #uncover("3-")[
    I'm not trying to say #hl[don't use Overleaf]
    - AGPL software \<3 https://github.com/overleaf/overleaf #h(1fr) (idea for
      Godot?)
    - In the short term, it is #hl[much more productive]
  ]

  #grid(
    columns: (50%, 1fr),
    column-gutter: 1cm,
    [
      #uncover("4-")[

        #align(center, image(
          "assets/clipboard_2025-09-25-19-59-05.png",
          width: 100%,
        ))
      ]
    ],
    [
      #uncover("4-")[
        But if you become too used to their service... \
        #h(1fr) ... it'll cost you.
      ]
      #v(1cm)

      #uncover("5-")[
        The aim of #hl[this talk] is not to convince you one way or another
        - But to show you what else you can do #hl[if you have the time] to set
          it up
        - Everything is a #hl[trade off]
      ]
    ],
  )

  #uncover("6-")[
    #cbox[
      #set align(center)
      Make up your own mind :)
    ]
  ]
]

#sl(title: "Running local")[
  #image("assets/personal-setup.png")

  #uncover("2-")[
  #place(bottom + left, move(
    dy: -10cm,
    dx: 7cm,
    rect(inset: 10pt, radius: 5pt, fill: SECONDARY_COLOR, text(
      fill: PRIMARY_COLOR,
      weight: "black",
      size: 40pt,
      "Vim",
    )),
  ))
  ]

  #uncover("3-")[
  #place(bottom + left, move(
    dy: -9cm,
    dx: 14cm,
    rect(inset: 10pt, radius: 5pt, fill: SECONDARY_COLOR, text(
      fill: PRIMARY_COLOR,
      weight: "black",
      size: 40pt,
      "Okular",
    )),
  ))
  ]

  #uncover("4-")[
  #place(bottom + left, move(
    dy: -15cm,
    dx: 1cm,
    rect(inset: 10pt, radius: 5pt, fill: SECONDARY_COLOR, text(
      fill: PRIMARY_COLOR,
      weight: "black",
      size: 40pt,
      "Makefile",
    )),
  ))
  ]

  #uncover("5-")[
  Everything backup up with `git` to #hl[two remote] registries
  ]
]

#sl(title: "Tracking progress")[
  Because the code #hl[lives on my machine], I can #hl[interact] with it
  using #hl[tools] we've covered in the Developer Group

  #uncover("2-")[
  E.g. #hl[Git Hooks] (see #link(
    "https://github.com/astro-group-bristol/python-template",
  )[Hattie's Python Template])
  - Typst #hl[can't log] during compilation
  - Word count only visible in the compiled PDF
  - Use `pdftotext` (part of Tex Live):
  ]

  #uncover("3-")[
  #align(center)[
    ```bash
    $ pdftotext main.pdf - | grep "Total Word Count" | cut -d' ' -f 4
    46672
    ```
  ]
  ]

  #uncover("4-")[
  Bake it in with the #hl[`prepare-commit-msg` hook] so that `git`
  #hl[automatically adds] information to my commits
  ]

  #uncover("5-")[
  #align(center)[
    ```
    commit 467a5293976a3b7f7c775f5c42c36c8c18410f89
    Author: fjebaker <fergus@cosroe.com>
    Date:   Thu Aug 28 19:54:13 2025 +0100

        feat: finished observables and redshift

        Total-Word-Count: 28397
        Placeholders: 21
    ```
  ]
  Using #hl[`git-interpret-trailers(1)`] to add structured #hl[key-value] pairs
  ]
]

#sl[
  #hl[git trailers] can be easily queried
  #align(center)[
    ```
    git log --format='%(trailers:key=Total-Word-Count)' | grep -v "^$"
    ```
  ]

  #uncover("2-")[
  Dump it to a data file and use a small #hl[GNU Plot] script
  #align(center, image("assets/gnu-plot-progress.png", width: 12cm))
  ]

  #uncover("3-")[
  - Curves of #hl[best fit] to track my progress
  ]
]

#sl(title: "Word count != completion")[
  Annotate all sections headings with a comment
  #align(center)[
    ```typst
    // sec: STATUS
    = Introduction
    ```
  ]
  where #hl[`STATUS`] is one of #hl[`(todo|progress|done)`].

  #uncover("2-")[
    Wrote \~150 lines of Python to #hl[extract this] information and
    #hl[summarise it] in various ways (using RegEx, see #link(
      "https://github.com/astro-group-bristol/developer-group/issues/14",
    )[Joe's talk])
  ]
  #grid(
    columns: (50%, 1fr),
    [
      #set align(center)
      #uncover("3-")[
        ```
        $ python meta/progress.py
        -- Progress summary --
        Total sections  : 80
        In-progress     : 0
        Done            : 80
        Todo            : 0

        % done          : 100.00
        % progress      : 0.00
        Total % (est)   : 100.00
        ```
      ]
    ],
    [
      #uncover("4-")[
        #image("assets/progress-list.png")
      ]
    ],
  )
  #uncover("5-")[
    - Similar to an #hl[Advent of Code] parsing problem
  ]
]

#sl(title: "Snippets")[
  Writing is an #hl[endurance task]
  - The #hl[easier] you can make it, the #hl[longer you can work]

  #uncover("2-")[
    Finger gymnastics is #hl[mental tedium]
    - Interrupting a thought to think about how to insert something isn't good
  ]

  #uncover("3-")[
    Your editor likely supports something like #hl[snippets]
    - Like a structured auto-complete that you define
  ]

  #grid(
    columns: (50%, 1fr),
    [
      #align(center)[
        #uncover("4-")[
          ```typst
          PLA<Enter>

          becomes

          #addfigure(PLACEHOLDER, caption:[
            #todo[TODO]
          ]) <$0>
          ```
        ]
      ]

      #uncover("5-")[
        #hl[Cast a wide net]: it is #hl[easier to delete] code or text than it
        is to #hl[insert it]
      ]
    ],
    [
      #set align(center)
      #uncover("4-")[
        ```typst
        em<Enter> becomes #emph[$1] $0

        gri<Enter>

        becomes

        #grid(
            columns: (50%, 1fr),
            [
              $0
            ],
            [
            ]
        )
        ```
      ]
    ],
  )

  #uncover("5-")[
    Automate the boring things in a #hl[predictable way], minimises frustration
    #h(1fr) AI :\(
  ]
]

#sl(title: "ADSQ")[
  #hl[NASA/ADS] is maybe the best thing in astronomy / astrophysics
  - But the website is too modern and horrible

  #uncover("2-")[
  #hl[Tools] for doing #hl[genuinely useful] things:
  - #link("https://github.com/astro-group-bristol/tex-tech")[astro-group-bristol/tex-tech]
  ]

  #uncover("3-")[
  `adsq.py` is a CLI for #hl[querying ADS] for papers and citations
  ```bash
  $ adsq --author Fabian --year 1989 --author White Cygnus
          Author: A. C. Fabian; M. J. Rees; L. Stella; N. E. White
            Date: 1989-05-01T00:00:00Z
           Title: X-ray fluorescence from the inner disc in Cygnus X-1.
         Bibcode: 1989MNRAS.238..729F
             URL: https://ui.adsabs.harvard.edu/abs/1989MNRAS.238..729F/abstract
           Links: - simbad  http://$SIMBAD$/simbo.pl?bibcode=1989MNRAS.238..729F
                  - ned  https://ned.ipac.caltech.edu/uri/NED::InRefcode/1989MNRAS.238..729F
                  - spires  http://inspirehep.net/search?p=find+j+MNRAA,238,729
                  - electr (open) https://doi.org/10.1093/mnras/238.3.729
                  - gif (open) http://articles.adsabs.harvard.edu/full/1989MNRAS.238..729F
                  - article (open) http://articles.adsabs.harvard.edu/full/1989MNRAS.238..729F
             pub: Monthly Notices of the Royal Astronomical Society
  citation_count: 1446
  ```

  Combine with `grep` or `less` to view interactively
  ]
]

#sl(title: "Citations")[
  Grab the BibTeX citation entry:
  #align(center)[
    ```bash
    $ adsq -b 1989MNRAS.238..729F | pc
    @ARTICLE{1989MNRAS.238..729F,
           author = {{Fabian}, A.~C. and {Rees}, M.~J. and {Stella}, L. and {White}, N.~E.},
            title = "{X-ray fluorescence from the inner disc in Cygnus X-1.}",
          journal = {\mnras},
         keywords = {Accretion Disks, Black Holes (Astronomy), Cygnus Constellation, X Ray Fluorescence, X Ray Spectra, Black Body Radiation, Emission Spectra, Line Spectra, Red Shift, Astrophysics},
             year = 1989,
            month = may,
           volume = {238},
            pages = {729-736},
              doi = {10.1093/mnras/238.3.729},
           adsurl = {https://ui.adsabs.harvard.edu/abs/1989MNRAS.238..729F},
          adsnote = {Provided by the SAO/NASA Astrophysics Data System}
    }
    ```
  ]

  Saved me #hl[hours]

  Aside: `pc` is one of my #hl[aliases] which expands to `tee /dev/tty | wl-copy`


  #uncover("2-")[
  #cbox[
    By using command line tools, you get a *`history` for free*!
    - Tip: `fzf` for reverse-history search (#link("https://github.com/junegunn/fzf")[junegunn/fzf])
  ]
  ]
]

#sl(title: "Automating the boring bits")[
  GNU Make is ubiquitous
  - Use it to script things you commonly do

  #align(center)[
    ```make
    all: src/main.pdf

    push:
        git push origin main
        git push srht main

    ctags:
        ctags -R code ~/.julia/dev/Gradus ~/.julia/dev/SpectralFitting --languages=Julia

    src/main.pdf: src/main.typ
        typst compile --input git-revision=$(shell git rev-parse HEAD) $< $@

    format:
        $(FORMATCMD) $< src/template.typ
        $(JULIAFORMAT)
    ```
  ]

  It's worth learning a #hl[minimal set] of Make concepts, such as how it
  #hl[caches targets]
  #align(center)[
    ```
    $ make
    typst compile --input git-revision=1b5fe0127e6e8695215b82230bc40cbfdd06fa07 ...
    $ make
    make: Nothing to be done for 'all'.
    ```
  ]
]

#sl(title: "Rebuild on save")[

  #v(2cm)

  `entr` for Linux
  - #link("https://github.com/eradman/entr")[eradman/entr]

  Uses #hl[inotify] to trigger events when things happen on the filesystem

  #quote[Run arbitrary commands when files change] -- so lets #hl[recreate Overleaf] locally:
  #align(center)[
  ```make
  watch:
      echo "src/main.typ" | entr -s 'make'
  ```
  ]
  Whenever `src/main.typ` updates, it will run `make`.

  #h(1fr) #hl[This works for anything!]


  #uncover("2-")[
  #v(1fr) Fergus should do a demo of this now.
  ]
]

#sl(title: "Long running compute")[
  Use #hl[`tmux`] or #hl[`screen`]
  - Both are equally good, my slight preference is `tmux`

  #align(center)[
    #hl[Tmux basics]
    ```
    tmux                      # start tmux
    tmux ls                   # list sessions
    tmux a -t 0               # rejoin session 0

    Ctrl-b %                  # split vertically
    Ctrl-b "                  # split horizontally
    Ctrl-b arrows             # move between panes

    Ctrl-b d                  # detach

    Ctrl-b :                  # enter commands `set -g mouse on`
    ```
  ]
  Jobs running in `tmux` #hl[persist when you log out]!

  Combine with `entr` to get a cheeky notification system working (\~;

  - Run commands on your #hl[own machine] when things on the remote file system change!
]

#sl(title: "Graphics")[

  We've had talks on using #hl[GIMP] (see #link("https://github.com/astro-group-bristol/developer-group/issues/95")[Joe's talk])
  - Also an informal session on using #hl[Inkscape]

  #uncover("2-")[
  Touch up annotations and labels
  - Also #hl[reduce file sizes] (`Ctrl-a` to select all and `Ctrl-l` to simplify)
  - Make your own "publication quality" figures

  #grid(
    column-gutter: 1cm,
      columns: (50%, 1fr),
      [
  #align(center, image("assets/xray-binaries.png", width: 100%))
      ],
      [
        #uncover("3-")[
        Have a single #hl[plotting template] that you reuse on all figures
        - Ensure the font size matches the rest of your document
        ]

        #uncover("4-")[
        For the #hl[Julia] users
        - It's very easy to modify the display backends
        - Get it to #hl[save every figure] you make!
        ]
      ]
  )
  ]
]

#sl[
  #v(1cm)
  If you're #hl[interested in more], I wrote an in-depth #hl[blog post] about these tools:
  #align(center)[ https://cosroe.com/ ]
  #align(center, image("assets/clipboard_2025-09-25-19-47-55.png", width: 90%))
]


#slide[
  #set page(fill: PRIMARY_COLOR, footer: none)
  #set text(fill: SECONDARY_COLOR)
  #v(0.5cm)
  #par(spacing: 0pt, text(size: 105pt, weight: "bold")[Summary])

  - Use things that can *talk to each other*. Command line is great for this, SaaS not so much...

  - Writing a long piece of work needs something to break up the monotony

  - I'd feel rejuvenated after wasting a few hours making a new tool to make my subsequent life easier

  - Doing things *locally* is good for the *morale* :)

  - *Donating* to open source is good for the *soul*


  Thank you! \<3
  #v(-1.5cm)


  #set align(right)
  #v(1fr)
  *Slides & material:*\
  #link("https://github.com/astro-group-bristol/thesis-tools")\
  *Contact:*\
  #link("fergus@cosroe.com") \
  #link("https://github.com/fjebaker") \
  #link("www.cosroe.com") \
  #set text(size: 15pt)
  \
  Figures rendered using Makie.jl and GNUPlot.\
  Fonts: Atkinson Hyperlegible, Adelphe Germinal (OFL).\
  Slides made with Typst.
]

#sl(fill: PRIMARY_COLOR)[
  #set text(fill: SECONDARY_COLOR)
  #set align(center)
  #v(7cm)

  #text(weight: "black", size: 120pt)[Pub?]

  #uncover("2-")[
  #place(bottom+left, image("./assets/raffle.png"))
  ]

]
