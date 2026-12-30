;;; antlrv4-mode.el --- Major mode for ANTLRv4 grammars -*- lexical-binding: t; -*-

;;; Commentary:

;; A small major mode for ANTLRv4 grammar files (`.g4'): syntax table and
;; a few font-lock rules.  Derived from `prog-mode'.

;;; Code:

;; Syntax table: `//' comments, single-quoted strings, `-' and `_' as word
;; constituents so that rule names are highlighted as one word.
(defconst antlrv4-mode-syntax-table
  (let ((table (make-syntax-table)))
    ;; ' is a string delimiter; " is not.
    (modify-syntax-entry ?' "\"" table)

    ;; / is punctuation, but // starts a comment that ends at the newline.
    (modify-syntax-entry ?/ ". 12" table)
    (modify-syntax-entry ?\n ">" table)

    ;; - and _ are word constituents.
    (modify-syntax-entry ?_ "w" table)
    (modify-syntax-entry ?- "w" table)

    ;; Operators are symbol constituents.
    (modify-syntax-entry ?*  "_" table)
    (modify-syntax-entry ?+  "_" table)
    (modify-syntax-entry ??  "_" table)
    (modify-syntax-entry ?!  "_" table)
    (modify-syntax-entry ?=  "_" table)

    ;; Punctuation.
    (modify-syntax-entry ?:  "." table)
    (modify-syntax-entry ?\; "." table)
    (modify-syntax-entry ?|  "." table)

    ;; Parentheses are the only brackets.
    (modify-syntax-entry ?\( "()" table)
    (modify-syntax-entry ?\) ")(" table)

    table)
  "Syntax table used in `antlrv4-mode' buffers.")

(defvar antlrv4-mode-abbrev-table nil
  "Abbreviation table used in `antlrv4-mode' buffers.")

(define-abbrev-table 'antlrv4-mode-abbrev-table
  '())

;; Font-lock rules: keywords, option names, a rule name alone on its line and
;; the identifiers that follow whitespace.
(defconst antlrv4-mode--font-lock-defaults
  '(("grammar\\|annotations" . 'font-lock-keyword-face)
    ("separator\\|description\\|dublication\\|substitute_count\\|auto_substitute"
     . 'font-lock-constant-face)
    ("^\\([[:word:]_-]+\\) *$" . (1 'font-lock-variable-name-face))
    (" +\\([[:word:]_-]+\\)" . (1 'font-lock-type-face)))
  "Font-lock keywords of `antlrv4-mode'.")

;;;###autoload
(define-derived-mode antlrv4-mode prog-mode "AntlrV4"
  "Major mode for editing ANTLRv4 grammar files."
  :syntax-table antlrv4-mode-syntax-table
  :abbrev-table antlrv4-mode-abbrev-table
  (setq-local font-lock-defaults '(antlrv4-mode--font-lock-defaults))
  ;; Let `comment-dwim' (\\[comment-dwim]) use `//' comments.
  (setq-local comment-start "// ")
  (setq-local comment-end ""))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.g4\\'" . antlrv4-mode))

(provide 'antlrv4-mode)

;;; antlrv4-mode.el ends here
