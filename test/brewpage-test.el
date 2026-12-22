;;; brewpage-test.el --- Tests for brewpage -*- lexical-binding: t; -*-

;; Run: emacs -Q --batch -L . -l test/brewpage-test.el -f ert-run-tests-batch-and-exit

;;; Code:

(require 'cl-lib)
(require 'ert)
(require 'brewpage)

(defconst brewpage-test-link "https://brewpage.app/x/a1b2c3d4e5")
(defconst brewpage-test-manage "https://brewpage.app/manage/html/x/a1b2c3d4e5#k=secret")
(defconst brewpage-test-previous "https://brewpage.app/manage/html/x/previous00#k=old")
(defconst brewpage-test-hint " (edit or delete: M-x brewpage-copy-manage-link)")

(defun brewpage-test-publish (listed manage)
  "Publish \"hi é\"; the stub answers LISTED and MANAGE.  Return what was sent and shown."
  (let (sent)
    (cl-letf (((symbol-function 'url-retrieve-synchronously)
               (lambda (url &rest _)
                 (setq sent (list url url-request-data))
                 (with-current-buffer (generate-new-buffer " *stub*")
                   (insert "HTTP/1.1 201 Created\n\n"
                           (json-encode `((link . ,brewpage-test-link) (listed . ,listed)
                                          ,@(and manage `((manageUrl . ,manage))))))
                   (current-buffer)))))
      (with-temp-buffer
        (insert "hi é")
        (let ((shown (brewpage-publish-buffer)))
          (append sent (list shown)))))))

(ert-deftest brewpage-test-publish-and-manage ()
  "GIVEN a setting and an answer WHEN a buffer is published THEN request, messages and copies match."
  (let ((body (encode-coding-string "{\"content\":\"hi é\"}" 'utf-8))
        (api "https://brewpage.app/api/html")
        (unlisted (concat "Published (unlisted link): " brewpage-test-link))
        (copied "Copied the management link.  Keep it private."))
    (dolist (row `(("default" nil nil :json-false ,brewpage-test-manage
                    ,api ,(concat unlisted brewpage-test-hint) ,copied)
                   ("old public namespace" nil "public" :json-false ,brewpage-test-manage
                    ,api ,(concat unlisted brewpage-test-hint) ,copied)
                   ("public" t nil t ,brewpage-test-manage
                    ,(concat api "?ns=public")
                    ,(concat "Published (public, listed in the gallery): " brewpage-test-link brewpage-test-hint) ,copied)
                   ("no management link in the answer" nil nil :json-false nil
                    ,api ,unlisted "No management link for the last published page")))
      (cl-destructuring-bind (name public namespace listed manage url message manage-message) row
        (ert-info (name :prefix "case: ")
          (brewpage-test-publish :json-false brewpage-test-previous)
          (let ((brewpage-public public)
                kill-ring)
            (with-suppressed-warnings ((obsolete brewpage-namespace))
              (setq brewpage-namespace namespace))
            (should (equal (append (brewpage-test-publish listed manage)
                                   (list (brewpage-copy-manage-link) kill-ring))
                           (list url body message manage-message
                                 (append (and manage (list manage)) (list brewpage-test-link)))))))))))

;;; brewpage-test.el ends here
