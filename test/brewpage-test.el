;;; brewpage-test.el --- Tests for brewpage -*- lexical-binding: t; -*-

;; Run: emacs -Q --batch -L . -l test/brewpage-test.el -f ert-run-tests-batch-and-exit

;;; Code:

(require 'cl-lib)
(require 'ert)
(require 'brewpage)

(defconst brewpage-test-link "https://brewpage.app/x/a1b2c3d4e5")

(defun brewpage-test-publish (listed)
  "Publish \"hi é\" against a stub answering LISTED; return what was sent and shown."
  (let (sent kill-ring)
    (cl-letf (((symbol-function 'url-retrieve-synchronously)
               (lambda (url &rest _)
                 (setq sent (list url url-request-data))
                 (with-current-buffer (generate-new-buffer " *stub*")
                   (insert "HTTP/1.1 201 Created\n\n"
                           (json-encode `((link . ,brewpage-test-link) (listed . ,listed))))
                   (current-buffer)))))
      (with-temp-buffer
        (insert "hi é")
        (let ((shown (brewpage-publish-buffer)))
          (append sent (list shown (car kill-ring))))))))

(ert-deftest brewpage-test-visibility ()
  "GIVEN a visibility setting WHEN a buffer is published THEN request and message match it."
  (let ((body (encode-coding-string "{\"content\":\"hi é\"}" 'utf-8))
        (api "https://brewpage.app/api/html"))
    (dolist (row `(("default" nil nil :json-false ,api "Published (unlisted link): ")
                   ("old public namespace" nil "public" :json-false ,api "Published (unlisted link): ")
                   ("public" t nil t ,(concat api "?ns=public") "Published (public, listed in the gallery): ")))
      (cl-destructuring-bind (name public namespace listed url message) row
        (ert-info (name :prefix "case: ")
          (let ((brewpage-public public))
            (with-suppressed-warnings ((obsolete brewpage-namespace))
              (setq brewpage-namespace namespace))
            (should (equal (brewpage-test-publish listed)
                           (list url body (concat message brewpage-test-link) brewpage-test-link)))))))))

;;; brewpage-test.el ends here
