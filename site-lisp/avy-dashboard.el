;;; avy-dashboard.el --- Avy jump targets for dashboard items -*- lexical-binding: t; -*-

;;; Commentary:

;; `avy-dashboard' adds avy jump targets to the recent files, bookmarks,
;; projects and registers shown in a `dashboard-mode' buffer.

;;; Code:

(require 'dashboard)
(require 'avy)
(require 'bookmark)
(require 'recentf)

(defvar avy-dashboard--backing-item-lists
  '((recents . recentf-list)
    (bookmarks . bookmark-all-names)
    (projects . dashboard-projects-backend-load-projects)
    (registers . register-alist))
  "Alist mapping dashboard item types to a list or a function returning one.")

;;;###autoload
(defun avy-dashboard ()
  "Use avy to provide jump targets in a dashboard buffer.
While avy is active, the dashboard shortcuts are unavailable."
  (interactive)
  (unless (derived-mode-p 'dashboard-mode)
    (user-error "Can only be used in dashboard-mode buffers"))

  ;; Refresh first: if the layout changed (for example the banner), the
  ;; positions that avy computes would be wrong.
  (dashboard-refresh-buffer)

  (let ((win (selected-window))
        (pos-list nil))
    (save-excursion
      (dolist (type-and-list avy-dashboard--backing-item-lists)
        (let* ((typeitem (car type-and-list))
               (list-or-fn (cdr type-and-list))
               (list-size (cdr (assq typeitem dashboard-items))))
          ;; Item types that the dashboard does not show have no list size.
          (when list-size
            (dolist (list-item
                     (dashboard-subseq (if (functionp list-or-fn)
                                           (funcall list-or-fn)
                                         (symbol-value list-or-fn))
                                       list-size))
              (goto-char (point-min))
              ;; Registers and bookmarks are composite strings that must be
              ;; reconstructed; dashboard does most of the work for bookmarks.
              (pcase typeitem
                ('registers
                 (setq list-item
                       (format "%c - %s" (car list-item)
                               (register-describe-oneline (car list-item)))))
                ('bookmarks
                 (setq list-item
                       (dashboard-bookmarks--format-name-and-path
                        list-item
                        (dashboard-shorten-path
                         (bookmark-get-filename list-item) 'bookmarks)))))
              ;; The item is preceded by the line start or whitespace and
              ;; followed by the line end.  The position is paired with the
              ;; window, which is the format avy expects.
              (when (re-search-forward
                     (concat "\\(^\\|[[:space:]]\\)" (regexp-quote list-item) "$")
                     nil t)
                ;; Offset 3 back from the start of the string for aesthetics.
                (push (cons (max (point-min) (- (match-beginning 0) 3)) win)
                      pos-list)))))))
    ;; `avy-process' returns the position of the selected candidate.
    (let ((selection (avy-process pos-list)))
      (when (numberp selection)
        (goto-char selection)))))

(provide 'avy-dashboard)

;;; avy-dashboard.el ends here
