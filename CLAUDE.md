# CLAUDE.md

Personal site and blog, written in Typst and built with Hugo. See `README.md`
for how posts are written, previewed (`./writing`) and deployed.

## Git: the repo keeps exactly one commit

The history on GitHub must always look like the first commit ever: `main` is a
single root commit with no parents, so nobody can browse earlier versions of
the site. Never push an ordinary commit on top of the existing one.

To push, run `./publish` (only when asked, as usual). It stages everything,
replaces the whole history with one new root commit holding the current files,
with the same fixed message every time, and force-pushes it with
`--force-with-lease`. It asks for confirmation when run in a terminal, and
skips the question when run without one, as you run it. So before running it,
check `git status` yourself for anything that shouldn't go up (secrets, build
output). Posts marked `draft: true` are left out of the commit, so their
text stays on this machine.

- Never use `git commit` + `git push`, and never `--no-verify`. The pre-push
  hook in `.githooks/pre-push` refuses any push with more than one commit.
  It's switched on by `git config core.hooksPath .githooks`, which is local
  config, so a fresh clone needs that run once.
- Don't add `Co-Authored-By` trailers or other attribution. The commit uses
  the repo's git identity (Seyoon Park).
- If the push is rejected because the remote moved, fetch and look at what
  changed before overwriting it.

What this doesn't hide: GitHub can keep commits that were overwritten, and
anyone who has a commit's SHA can still open it for a while, for example
through the links on old GitHub Actions deploy runs. To get rid of them for
good, delete the old workflow runs and ask GitHub Support to garbage-collect
the repository.
