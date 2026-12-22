;;; brewpage.el --- Publish buffers/regions to brewpage.app -*- lexical-binding: t; -*-

;; Copyright (C) 2026 Maksim Kochetkov

;; Author: Maksim Kochetkov <apmatypa88@gmail.com>
;; Assisted-by: Claude Code:claude-fable-5-1
;; Maintainer: Maksim Kochetkov <apmatypa88@gmail.com>
;; Version: 0.3.0
;; URL: https://github.com/kochetkov-ma/brewpage-emacs
;; Package-Requires: ((emacs "27.1"))
;; Keywords: tools, convenience
;; SPDX-License-Identifier: MIT

;; Permission is hereby granted, free of charge, to any person obtaining a copy
;; of this software and associated documentation files (the "Software"), to deal
;; in the Software without restriction, including without limitation the rights
;; to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
;; copies of the Software, and to permit persons to whom the Software is
;; furnished to do so, subject to the following conditions:
;;
;; The above copyright notice and this permission notice shall be included in
;; all copies or substantial portions of the Software.
;;
;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
;; IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
;; FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL THE
;; AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
;; LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
;; OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
;; THE SOFTWARE.

;;; Commentary:

;; Publish Emacs buffers or regions to brewpage.app, a simple pastebin service.
;; After publishing, the generated URL is copied to the kill ring and displayed
;; in the minibuffer for easy sharing.
;;
;; Usage:
;;   M-x brewpage-publish-region    - Publish selected region
;;   M-x brewpage-publish-buffer    - Publish entire buffer
;;   M-x brewpage-copy-manage-link  - Copy the last page's private
;;                                    management link (edit or delete it)
;;
;; Pages are unlisted by default: only people with the link can open them.
;; To list pages in the public BrewPage gallery, where anyone and search
;; engines can find them:
;;   (setq brewpage-public t)

;;; Code:

(require 'json)
(require 'url)

(defgroup brewpage nil
  "Publish buffers and regions to brewpage.app."
  :group 'tools
  :prefix "brewpage-")

(defcustom brewpage-api-endpoint "https://brewpage.app/api/html"
  "The brewpage.app API endpoint for publishing HTML."
  :type 'string
  :group 'brewpage)

(defcustom brewpage-public nil
  "If non-nil, list published pages in the public BrewPage gallery.
Otherwise a page is unlisted: only people with its link can open it."
  :type 'boolean
  :group 'brewpage)

(defvar brewpage-namespace nil
  "Has no effect: BrewPage never read it.")
(make-obsolete-variable 'brewpage-namespace 'brewpage-public "0.2.0")

(defcustom brewpage-copy-to-clipboard t
  "If non-nil, copy the published URL to the `kill-ring'."
  :type 'boolean
  :group 'brewpage)

(defvar brewpage--manage-link nil
  "Key to the last published page: memory only, never shown.")

;;;###autoload
(defun brewpage-publish-region (start end)
  "Publish the region between START and END to brewpage.app.
The generated URL is copied to the `kill-ring' and displayed in
the minibuffer."
  (interactive "r")
  (let* ((content (buffer-substring-no-properties start end))
         ;; `url-request-data' must be unibyte: url.el refuses to send a
         ;; multibyte request body.
         (json-payload (encode-coding-string
                        (json-encode `(("content" . ,content)))
                        'utf-8))
         ;; The API reads the namespace only from the query.
         (endpoint (concat brewpage-api-endpoint
                           (and brewpage-public "?ns=public")))
         (url-request-method "POST")
         (url-request-extra-headers
          '(("Content-Type" . "application/json; charset=utf-8")))
         (url-request-data json-payload)
         (buffer (progn (message "Publishing to brewpage.app...")
                        (url-retrieve-synchronously endpoint t t)))
         response-data)
    (unless buffer
      (error "No response from %s" endpoint))
    (unwind-protect
        (with-current-buffer buffer
          (goto-char (point-min))
          (search-forward "\n\n" nil t)
          ;; The response body is raw bytes; decode before parsing.
          (setq response-data
                (json-read-from-string
                 (decode-coding-string
                  (buffer-substring-no-properties (point) (point-max))
                  'utf-8))))
      (kill-buffer buffer))
    (let ((link (cdr (assq 'link response-data))))
      (if link
          (progn
            (setq brewpage--manage-link (cdr (assq 'manageUrl response-data)))
            (when brewpage-copy-to-clipboard
              (kill-new link))
            ;; JSON false decodes to the non-nil `:json-false'.
            (message "Published (%s): %s%s"
                     (if (eq (cdr (assq 'listed response-data)) t)
                         "public, listed in the gallery"
                       "unlisted link")
                     link
                     (if brewpage--manage-link
                         " (edit or delete: M-x brewpage-copy-manage-link)"
                       "")))
        (message "Failed to parse response: %s" response-data)))))

;;;###autoload
(defun brewpage-publish-buffer ()
  "Publish the entire buffer to brewpage.app."
  (interactive)
  (brewpage-publish-region (point-min) (point-max)))

(defun brewpage-copy-manage-link ()
  "Copy the private management link of the last published page."
  (interactive)
  (if brewpage--manage-link
      (progn
        (kill-new brewpage--manage-link)
        (message "Copied the management link.  Keep it private."))
    (message "No management link for the last published page")))

(provide 'brewpage)
;;; brewpage.el ends here
