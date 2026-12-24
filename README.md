# brewpage-emacs

Publish Emacs buffers and regions to [brewpage.app](https://brewpage.app) directly from your editor.

## Installation

### Via MELPA

`brewpage` is available on [MELPA](https://melpa.org/#/brewpage) and [MELPA Stable](https://stable.melpa.org/#/brewpage). With either archive in `package-archives`, run `M-x package-install RET brewpage RET`, or:

```elisp
(use-package brewpage
  :ensure t)
```

Or with `straight.el`:

```elisp
(use-package brewpage
  :straight (:host github :repo "kochetkov-ma/brewpage-emacs"))
```

### Manual

Clone this repository and add to your `load-path`:

```elisp
(add-to-list 'load-path "~/.emacs.d/lisp/brewpage-emacs")
(require 'brewpage)
```

## Usage

### Commands

- `M-x brewpage-publish-buffer` — Publish the entire buffer
- `M-x brewpage-publish-region` — Publish the selected region
- `M-x brewpage-copy-manage-link` — Copy the management link of the last published page: open it in a browser to edit or delete the page. Keep it private, anyone who has it can do the same. The package holds it in memory only, so copy it before you quit Emacs or publish another page.

After publishing, the generated URL is automatically copied to your kill-ring and displayed in the minibuffer.

The publish commands are autoloaded, so no explicit `(require 'brewpage)` is needed when installing through `package.el`.

Buffer content is sent as UTF-8, so non-ASCII text (Cyrillic, CJK, emoji, typographic dashes) round-trips unchanged.

### Who can see a page

Pages are unlisted by default: only people with the link can open them. To list your pages in the public BrewPage gallery, where anyone and search engines can find them, set `brewpage-public` to `t`. The message after each publish says which one you got.

### Configuration

```elisp
(use-package brewpage
  :custom
  (brewpage-copy-to-clipboard t)
  (brewpage-public nil))
```

- `brewpage-api-endpoint` — The API endpoint (default: `https://brewpage.app/api/html`)
- `brewpage-public` — List published pages in the public gallery (default: `nil`, unlisted)
- `brewpage-copy-to-clipboard` — Copy URL to kill-ring after publishing (default: `t`)

`brewpage-namespace` from older versions has no effect; remove it from your configuration.

## Requirements

- Emacs 27.1+
- No external dependencies (uses built-in `url.el`)

## License

MIT — see the [LICENSE](LICENSE) file.

## About brewpage.app

[brewpage.app](https://brewpage.app) hosts HTML pages, Markdown, text and files and returns a shareable link. Free, no account, no API key.

[brewpage-templates](https://github.com/kochetkov-ma/brewpage-templates) has the code of the 27 official templates, one HTML file each, such as games, forms, polls and planners that save what visitors enter.

---

Also by the author: [Yasna](https://yasna.bot) — a personal AI assistant for work and family in Telegram and MAX.
