// Theorem, lemma, corollary, definition, example, remark, proof and qed, for PDF
// and HTML export. Used by my lecture notes (@local/statements:0.1.0) and the blog.
//
//   #show: statements
//   #lemma(title: [Sylvester])[...] <syl>
//   #proof[...]
//
// Each kind has its own counter. With numbered headings, statements count
// within each top-level section (Lemma 2.1), otherwise through the document.
// Only labelled display equations are numbered.

#let _kinds = ("theorem", "lemma", "corollary", "definition", "example", "remark")

#let _number(n) = {
  let h = counter(heading).get()
  if heading.numbering != none and h.len() > 0 and h.first() > 0 {
    numbering("1.1", h.first(), n)
  } else { numbering("1", n) }
}

#let _env(kind, name, body-style: it => it) = (title: none, body) => figure(
  kind: "notes-" + kind,
  supplement: name,
  numbering: _number,
  caption: title,
  outlined: false,
  body-style(body),
)

#let theorem = _env("theorem", [Theorem], body-style: emph)
#let lemma = _env("lemma", [Lemma], body-style: emph)
#let corollary = _env("corollary", [Corollary], body-style: emph)
#let definition = _env("definition", [Definition])
#let example = _env("example", [Example])
#let remark = _env("remark", [Remark])

// The end-of-proof box, pushed to the right of the line.
#let qed = context if target() == "html" {
  html.elem("span", attrs: (class: "qed"))
} else [#h(1fr) $square$]

#let proof(body) = context if target() == "html" {
  html.elem("div", attrs: (class: "proof"), [_Proof._ #body #qed])
} else {
  block(width: 100%, [_Proof._ #body #qed])
}

#let statements(body) = {
  show heading.where(level: 1): it => {
    if it.numbering != none { for k in _kinds { counter(figure.where(kind: "notes-" + k)).update(0) } }
    it
  }

  show selector.or(.._kinds.map(k => figure.where(kind: "notes-" + k))): it => {
    let content = {
      strong[#it.supplement #context it.counter.display(it.numbering)]
      if it.caption != none [ (#it.caption.body)]
      strong[.]
      [ ]
      it.body
    }
    context if target() == "html" {
      html.elem("div", attrs: (class: "statement"), content)
    } else {
      block(width: 100%, align(left, content))
    }
  }

  // HTML export doesn't draw equation numbers, so add them.
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): it => {
    if it.numbering == none { it } else if it.has("label") {
      context if target() == "html" {
        html.elem("div", attrs: (class: "equation"), {
          it
          html.elem("span", attrs: (class: "eqno"), counter(math.equation).display(it.numbering))
        })
      } else { it }
    } else [
      #counter(math.equation).update(n => n - 1)
      #math.equation(block: true, numbering: none, it.body)<notes-plain-eq>
    ]
  }

  // HTML export drops the brackets from equation references: "Equation (1)".
  show ref: it => context {
    let el = it.element
    if target() == "html" and el != none and el.func() == math.equation and el.numbering != none {
      link(el.location(), [#el.supplement #numbering(el.numbering, ..counter(math.equation).at(el.location()))])
    } else { it }
  }

  body
}
