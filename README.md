# fenwickyduck.github.io

Personal site and blog. Every page is written in [Typst](https://typst.app)
and built with [Hugo](https://gohugo.io).

## Writing a post

Add a `.typ` file to `content/writing/`; its name is the URL
(`blog-3.typ` → `/writing/blog-3/`).

```typ
#import "/typst/post.typ": *
#show: post.with(
  title: "Some post title",
  date: "2026-11-07",
  subtitle: [Optional line under the title, with $"maths"$.],
  description: "Optional summary for search results and link previews.",
  toc: true,       // contents list, if there are 3+ headings
  numbered: false, // numbered headings, and Lemma 2.1 instead of Lemma 1
  draft: true,
)

= A heading

Text, $x^2$ inline, footnotes#footnote[Like this.], and display maths:
$ sum_(k=1)^n k = (n(n+1))/2 $ <sum>

#lemma(title: [Name])[Statement.] <lem>
#proof[By @sum.]

#diagram(alt: "Two boxes")[#stack(dir: ltr, spacing: 8pt, rect[A], rect[B])]
```

Text, lists, links, tables, footnotes and code become HTML, and maths becomes
MathML. Shapes (`rect`, `stack`, `grid`, `line`, …) and anything inside
`#diagram` are drawn as SVG, in the text colour in dark mode.

`#theorem`, `#lemma`, `#corollary`, `#definition`, `#example`, `#remark` and
`#proof` come from `typst/statements/`, a package shared with my lecture notes
(`#import "@local/statements:0.1.0": *` there). Only labelled equations are
numbered.

`content/_index.typ` (home page) and `content/writing/_index.typ` use
`index.with(title: ..., description: ...)` instead.

## Running locally

```sh
./writing
```

This compiles the Typst, recompiles on save, and serves the site with drafts at
<http://localhost:1313>. It needs `typst` 0.15.1 and `hugo` 0.164 (extended) on
your `PATH`.

`scripts/typst.py` compiles `content/**/*.typ` with Typst's HTML export into
`.build/`, which `hugo.toml` mounts as content.

## Deploying

Pushing to `main` builds and deploys to GitHub Pages via
`.github/workflows/deploy.yml`.
