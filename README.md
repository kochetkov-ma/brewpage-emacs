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

After publishing, the generated URL is automatically copied to your kill-ring and displayed in the minibuffer.

Both commands are autoloaded, so no explicit `(require 'brewpage)` is needed when installing through `package.el`.

Buffer content is sent as UTF-8, so non-ASCII text (Cyrillic, CJK, emoji, typographic dashes) round-trips unchanged.

### Configuration

```elisp
(use-package brewpage
  :custom
  (brewpage-api-endpoint "https://brewpage.app/api/html")
  (brewpage-namespace "public")
  (brewpage-copy-to-clipboard t))
```

- `brewpage-api-endpoint` — The API endpoint (default: `https://brewpage.app/api/html`)
- `brewpage-namespace` — Default namespace for publishing (default: `public`)
- `brewpage-copy-to-clipboard` — Copy URL to kill-ring after publishing (default: `t`)

## Requirements

- Emacs 27.1+
- No external dependencies (uses built-in `url.el`)

## License

MIT — see the [LICENSE](LICENSE) file.

## About brewpage.app

[brewpage.app](https://brewpage.app) hosts HTML pages, Markdown, text and files and returns a shareable link. Free, no account, no API key.

---

Also by the author: [Yasna](https://yasna.bot) — a personal AI assistant for work and family in Telegram and MAX.
