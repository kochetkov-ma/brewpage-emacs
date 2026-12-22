# Changelog

## 0.2.0 (2026-12-22)

- Published pages are unlisted by default, only people with the link can open them, and the package now says so. To list pages in the public BrewPage gallery, set the new option `brewpage-public` to `t`.
- `brewpage-namespace` is obsolete. Its default `"public"` promised a public page, but BrewPage never read the option from this package: visibility followed the server's default, which is unlisted today. Setting it still has no effect, so a page never becomes public because of an old configuration.
- The message after a publish says whether the page is an unlisted link or public and listed in the gallery.
