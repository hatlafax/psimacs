;;; psimacs-c-style.el --- Psimacs C/C++ style for CC Mode and tree-sitter -*- lexical-binding: t; -*-

;; Keywords: c, tools

;;; Commentary:

;; Provides the Psimacs C/C++ coding style for the classic CC Mode modes
;; (`c-mode', `c++-mode') and the RET behaviour for both the classic and the
;; tree-sitter modes (`c-ts-mode', `c++-ts-mode').
;;
;; The style itself (`psimacs-c-style') is a CC Mode style.  The tree-sitter
;; modes ignore CC Mode styles; their indentation is configured with
;; `c-ts-mode-indent-style' and `c-ts-mode-indent-offset' instead.
;;
;; Usage:
;;
;;    (add-hook 'c-mode-common-hook #'psimacs-set-c-style)
;;    (add-hook 'c-mode-common-hook #'psimacs-make-newline-indent)
;;    (add-hook 'c-ts-base-mode-hook #'psimacs-make-newline-indent)

;;; Code:

;; `c-backward-syntactic-ws' is a macro, so CC Mode must be loaded at compile
;; time.  At run time the CC Mode engine is loaded by `c-mode' itself.
(eval-when-compile (require 'cc-mode))

;; Dynamic variables of the two mode families; declared so that the file
;; compiles without loading either of them.
(defvar c-mode-base-map)
(defvar c-ts-base-mode-map)
(defvar c-tab-always-indent)

(declare-function c-add-style "cc-mode")
(declare-function c-backward-sws "cc-engine")

;; A wrapper function is needed because `c-offsets-alist' lineup entries
;; must be functions or quantities, not compositions.
(defun psimacs-c-lineup-expression-plus-4 (_langelem)
  "Indent to the beginning of the current C expression plus 4 spaces.

This implements title \"Function Declarations and Definitions\"
of the Psimacs C++ Style Guide for the case where the previous
line ends with an open parenthesis.

\"Current C expression\", as per the Psimacs Style Guide and as
clarified by subsequent discussions, means the whole expression
regardless of the number of nested parentheses, but excluding
non-expression material such as \"if(\" and \"for(\" control
structures.

Suitable for inclusion in `c-offsets-alist'.  The argument
_LANGELEM is the syntactic element and is not used."
  (save-excursion
    (back-to-indentation)
    ;; Go to the beginning of the *previous* line.
    (c-backward-syntactic-ws)
    (back-to-indentation)
    (cond
     ;; A control structure to indent past is assumed to be at the beginning
     ;; of the line.
     ((looking-at "\\(\\(if\\|for\\|while\\)\\s *(\\)")
      (goto-char (match-end 1)))
     ;; For constructor initializer lists the reference point for the line-up
     ;; is the token after the initial colon.
     ((looking-at ":\\s *")
      (goto-char (match-end 0))))
    (vector (+ 4 (current-column)))))

;; The CC Mode style definition, registered by `psimacs-set-c-style'.
;;;###autoload
(defconst psimacs-c-style
  `((c-recognize-knr-p . nil)
    (c-basic-offset . 4)
    (indent-tabs-mode . nil)
    (c-comment-only-line-offset . 0)
    (c-hanging-braces-alist . ((defun-open after)
                               (defun-close before after)
                               (class-open after)
                               (class-close before after)
                               (inexpr-class-open after)
                               (inexpr-class-close before)
                               (namespace-open after)
                               (inline-open after)
                               (inline-close before after)
                               (block-open after)
                               (block-close . c-snug-do-while)
                               (extern-lang-open after)
                               (extern-lang-close after)
                               (statement-case-open after)
                               (substatement-open after)))
    (c-hanging-colons-alist . ((case-label)
                               (label after)
                               (access-label after)
                               (member-init-intro before)
                               (inher-intro)))
    (c-hanging-semi&comma-criteria
     . (c-semi&comma-no-newlines-for-oneline-inliners
        c-semi&comma-inside-parenlist
        c-semi&comma-no-newlines-before-nonblanks))
    (c-indent-comments-syntactically-p . t)
    (comment-column . 40)
    (c-indent-comment-alist . ((other . (space . 2))))
    (c-cleanup-list . (brace-else-brace
                       brace-elseif-brace
                       brace-catch-brace
                       empty-defun-braces
                       defun-close-semi
                       list-close-comma
                       scope-operator))
    (c-offsets-alist . ((arglist-intro psimacs-c-lineup-expression-plus-4)
                        (func-decl-cont . ++)
                        (member-init-intro . ++)
                        (inher-intro . ++)
                        (comment-intro . 0)
                        (arglist-close . c-lineup-arglist)
                        (topmost-intro . 0)
                        (block-open . 0)
                        (inline-open . 0)
                        (substatement-open . 0)
                        (statement-cont
                         .
                         (,(when (fboundp 'c-no-indent-after-java-annotations)
                             'c-no-indent-after-java-annotations)
                          ,(when (fboundp 'c-lineup-assignments)
                             'c-lineup-assignments)
                          ++))
                        (label . /)
                        (case-label . +)
                        (statement-case-open . +)
                        (statement-case-intro . +) ; case without braces
                        (access-label . /)
                        (innamespace . 0))))
  "Psimacs C/C++ Programming Style.")

;;;###autoload
(defun psimacs-set-c-style ()
  "Set the CC Mode style of the current buffer to the Psimacs style.
Meant to be added to `c-mode-common-hook'.  It has no effect in the
tree-sitter modes, which do not use CC Mode styles."
  (interactive)
  ;; The tree-sitter modes are registered as derived from the classic ones,
  ;; hence they must be excluded explicitly.
  (when (and (not (derived-mode-p 'c-ts-base-mode))
             (derived-mode-p 'c-mode 'c++-mode))
    (setq-local c-tab-always-indent t)
    (c-add-style "Psimacs" psimacs-c-style t)))

;;;###autoload
(defun psimacs-make-newline-indent ()
  "Make RET insert a newline and indent the new line in C and C++ buffers.
Meant to be added to `c-mode-common-hook' and `c-ts-base-mode-hook'.
The binding is made in the shared mode maps of both families, so
repeated calls are harmless."
  (interactive)
  (dolist (map (list (and (boundp 'c-mode-base-map) c-mode-base-map)
                     (and (boundp 'c-ts-base-mode-map) c-ts-base-mode-map)))
    (when (keymapp map)
      (keymap-set map "RET" #'newline-and-indent))))

(provide 'psimacs-c-style)
;;; psimacs-c-style.el ends here
