// Templates for the site's pages, compiled by scripts/typst.py.
//
//   #import "/typst/post.typ": *
//   #show: post.with(title: "...", date: "2026-08-12")   // a blog post
//   #show: index.with(title: "...")                      // a section page (_index.typ)

#import "statements/lib.typ": theorem, lemma, corollary, definition, example, remark, proof, qed, statements

// Draw `body` as an SVG figure, centred; `alt` is read by screen readers.
#let diagram(alt: none, body) = {
  let attrs = if alt == none { ("aria-hidden": "true") } else { (role: "img", "aria-label": alt) }
  html.elem("div", attrs: (class: "typst") + attrs, html.frame(body))
}

// Front matter for Hugo.
#let _meta(meta) = html.elem(
  "script",
  attrs: (type: "application/json", id: "typst-meta"),
  json.encode(meta, pretty: false),
)

#let _content(body) = {
  set text(lang: "en", region: "gb")
  show: statements

  // Typst's highlighting colours don't adapt to dark mode.
  show raw.where(block: true): it => html.elem(
    "pre",
    html.elem("code", attrs: if it.lang != none { (class: "language-" + it.lang) } else { (:) }, it.text),
  )

  // HTML export ignores align; keep its horizontal part as text-align.
  show align: it => {
    if target() != "html" { return it }
    let a = it.alignment
    let x = if a.axis() == none { a.x } else if a.axis() == "horizontal" { a } else { none }
    if x == none { it.body } else {
      html.elem("div", attrs: (style: "text-align: " + repr(x)), it.body)
    }
  }

  // HTML export ignores v; turn fixed amounts into blank space.
  show v: it => {
    if target() != "html" { return it }
    let a = it.amount
    if type(a) == relative { a = a.length }
    if type(a) != length { return none }
    html.elem("div", attrs: (style: "height: calc(" + str(a.em) + "em + " + str(a.abs.pt()) + "pt)", "aria-hidden": "true"))
  }

  // HTML has no equivalent of these, so draw them as SVG. Inside the SVG
  // target() is "paged", so nested ones are left alone.
  let draw(it) = if target() == "html" { diagram(it) } else { it }
  show rect: draw
  show square: draw
  show circle: draw
  show ellipse: draw
  show polygon: draw
  show line: draw
  show curve: draw
  show stack: draw
  show grid: draw
  show rotate: draw
  show scale: draw

  body
}

#let post(
  title: none,
  date: none,
  subtitle: none,
  description: none,
  toc: false,
  draft: false,
  numbered: false,
  body,
) = {
  assert(title != none, message: "post: a title is required")
  assert(date != none, message: "post: a date is required")
  let date = if type(date) == datetime { date.display("[year]-[month]-[day]") } else { date }

  let meta = (title: title, date: date, toc: toc, draft: draft)
  if description not in (none, "") { meta.description = description }
  _meta(meta)
  if subtitle not in (none, []) { html.elem("p", attrs: (id: "typst-subtitle"), subtitle) }

  set document(title: title)
  set heading(numbering: "1.1") if numbered
  _content(body)
}

#let index(title: none, description: none, aliases: (), body) = {
  assert(title != none, message: "index: a title is required")
  let meta = (title: title)
  if description not in (none, "") { meta.description = description }
  if aliases != () { meta.aliases = aliases }
  _meta(meta)

  set document(title: title)
  _content(body)
}
