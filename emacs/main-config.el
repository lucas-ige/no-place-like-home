;; -*- lexical-binding: nil; -*-
;;
;; This is my main emacs configuration file.
;;
;; Copyright (c) 2026 Institut des Géosciences de l'Environnement, Grenoble.
;;
;; License: BSD 3-Clause "New" or "Revised" License (BSD-3-Clause).

;; Auto-complete and its dependencies (https://github.com/auto-complete)

(add-to-list 'load-path "~/.emacs.d/packages/popup-el")
(add-to-list 'load-path "~/.emacs.d/packages/fuzzy-el")
(add-to-list 'load-path "~/.emacs.d/packages/auto-complete")
(require 'auto-complete)
(setq-default ac-sources '(ac-source-dictionary ac-source-words-in-same-mode-buffers))
(setq ac-auto-start 3)
(setq ac-auto-show-menu 0.4)
(setq ac-use-menu-map t)
(define-key ac-menu-map "C-p" 'ac-previous)
(define-key ac-menu-map "C-n" 'ac-next)
(set-face-background 'ac-candidate-face "darkslategray")
(set-face-foreground 'ac-candidate-face "plum")
(set-face-background 'ac-selection-face "plum")
(set-face-foreground 'ac-selection-face "darkslategray")
(global-auto-complete-mode t)

;; General "good-behavior" configuration

(setq make-backup-files nil)
(setq-default indent-tabs-mode nil)
(add-hook 'before-save-hook 'delete-trailing-whitespace)
(delete-selection-mode 1)
(electric-pair-mode 1)
(setq column-number-mode t)
(setq-default fill-column 79)
(if (version< emacs-version "27") () (global-display-fill-column-indicator-mode 1))
(setq-default truncate-lines t)

;; Editing functions

(defun kill-region-or-line ()
  (interactive)
  "Kill region if a region is selected, otherwise kill entire line."
  (if (use-region-p)
      (kill-region (region-beginning) (region-end))
      (kill-whole-line)
  )
)

(defun select-current-line ()
  "Move point and mark so that current line is selected."
  (beginning-of-line)
  (set-mark-command nil)
  (end-of-line)
)

(defun kill-ring-save-region-or-line ()
  (interactive)
  "Copy region if a region is selected, otherwise copy entire line."
  (if (use-region-p)
      (kill-ring-save (region-beginning) (region-end))
      (save-mark-and-excursion (select-current-line)
                               (kill-ring-save (region-beginning) (region-end))
      )
  )
)

(defun comment-or-uncomment-region-or-line ()
  (interactive)
  "Toggle comments on region if a region is selected, otherwise toggle comments on current line."
  (if (use-region-p)
      (comment-or-uncomment-region (region-beginning) (region-end))
      (save-mark-and-excursion (select-current-line)
                               (comment-or-uncomment-region (region-beginning) (region-end))
      )
  )
)

(defun make-banner ()
  "Turn the current line into a three-line comment banner.
If the line is not commented yet, comment it first using the
comment syntax of the current major mode. All three banner
lines have the same length, with exactly one space after the
opening and one space before the closing comment delimiter.

Examples:

Python:                          C:
  # ----------------------- #      /* ----------------------- */
  # This is a section title #      /* This is a section title */
  # ----------------------- #      /* ----------------------- */"
  (interactive)
  (let* (
         ;; Save current position
         (start-col (current-column))
         (start-line (line-beginning-position))
         ;; Get current indent and current line as raw strings
         (indent (apply 'string (make-list (current-indentation) ?\ )))
         (line (string-trim (buffer-substring-no-properties (line-beginning-position) (line-end-position))))
         ;; Determine the opening and closing sequence for the banner
         (cstart (or (and (boundp 'comment-start) comment-start) "#"))
         (cstart (if (string-suffix-p " " cstart) cstart (concat cstart " ")))
         (cend_tmp (or (and (boundp 'comment-end) comment-end) "#"))
         (cend_tmp (if (string-prefix-p " " cend_tmp) cend_tmp (concat " " cend_tmp)))
         (cend (if (string= cend_tmp " ") (apply 'string (reverse (string-to-list cstart))) cend_tmp))
         ;; Comment line if not already commented
         (start-col (+ start-col (if (string-prefix-p cstart line) 0 (length cstart))))
         (line (if (string-prefix-p cstart line) line (concat cstart line)))
         (line (if (string-suffix-p cend line) line (concat line cend)))
         ;; Create the banner
         (decoration (make-string (- (length line) (length cstart) (length cend)) ?-))
         (decoration (concat indent cstart decoration cend))
         (banner (concat decoration "\n" indent line "\n" decoration))
         )
    ;; Insert the banner
    (deactivate-mark)
    (delete-region (line-beginning-position) (line-end-position))
    (insert banner)
    (goto-char start-line)
    (forward-line 1)
    (move-to-column start-col)
    )
  )

(global-set-key (kbd "C-c y") #'make-banner)

;; Remap some keys for convenience

;; Moving around
(global-set-key (kbd "C-j") 'backward-word)
(global-set-key (kbd "C-l") 'forward-word)
(global-set-key (kbd "M-p") 'scroll-down)
(global-set-key (kbd "M-n") 'scroll-up)
(global-set-key (kbd "M-a") 'beginning-of-buffer)
(global-set-key (kbd "M-e") 'end-of-buffer)

;; Copying/cutting/pasting
(global-set-key (kbd "C-g") 'kill-ring-save-region-or-line)
(global-set-key (kbd "C-q") 'kill-region-or-line)
(global-set-key (kbd "C-u") 'backward-kill-word)
(global-set-key (kbd "C-v") 'yank)

;; Misc
(global-set-key (kbd "C-z") 'undo)
(global-set-key (kbd "C-t") 'fill-paragraph)
(global-set-key (kbd "C-y") 'comment-or-uncomment-region-or-line)
(global-set-key (kbd "<f12>") 'toggle-truncate-lines)

;; Minibuffer mode

(add-hook 'minibuffer-setup-hook (lambda () (local-set-key "\C-j" 'backward-word)))

;; Emacs-lisp mode

(add-hook 'emacs-lisp-mode-hook (lambda () (set-fill-column 119)))

;; Text mode

(add-to-list 'ac-modes 'text-mode)

;; CC modes (C, C++, Java, etc.)

(setq-default c-basic-offset 4)
(setq-default c-basic-indent 4)

;; Use clangd as LSP server
(if (eq (and (eq system-type 'gnu/linux) (call-process "which" nil nil nil "clangd")) 0)
    (progn
      (require 'eglot)
      (add-hook 'c-mode-hook 'eglot-ensure)
      (add-hook 'c++-mode-hook 'eglot-ensure)
      (add-hook 'c-or-c++-mode-hook 'eglot-ensure)
      )
  ())

;; Auto-format with clang-format on save
(defun format-current-buffer-with-clang-format ()
  (interactive)
  "Format current buffer with clang-format."
  (call-process "clang-format" nil nil nil "-i" (buffer-file-name))
  (revert-buffer-with-fine-grain :ignore-auto :noconfirm))
(if (eq (call-process "which" nil nil nil "clang-format") 0)
    (add-hook 'c-mode-hook (lambda () (
      add-hook 'after-save-hook 'format-current-buffer-with-clang-format nil t)))
  ())

;; Python mode

(add-hook 'python-mode-hook (lambda () (setq ac-user-dictionary
                                             '("cartopy"
                                               "plt.figure(figsize=(w_fig, h_fig))"
                                               "import numpy as np"
                                               "import xarray as xr"
                                               "import matplotlib as mpl"
                                               "import matplotlib.patches as patches"
                                               "import matplotlib.pyplot as plt"
                                               "plt.savefig(f\"{__file__[:-3]}.pdf\")"
                                               "plt.savefig(f\"{__file__[:-3]}.png\", dpi=300)"
                                               "raise NotImplementedError(msg)"
                                               "raise RuntimeError(msg)"
                                               "raise TypeError(msg)"
                                               "raise ValueError(msg)"
                                               "xarray"
                                               ))))

;; Use ruff for formatting and as LSP server
;; --> On GNU/Linux
(if (eq (and (eq system-type 'gnu/linux) (call-process "which" nil nil nil "ruff")) 0)
    (progn
      (with-eval-after-load 'eglot
        (add-to-list 'eglot-server-programs
                     '(python-base-mode . ("ruff" "server"))))
      (add-hook 'python-base-mode-hook
                (lambda ()
                  (eglot-ensure)
                  (add-hook 'after-save-hook 'eglot-format nil t))))
  ())
;; --> On MacOS, running eglot requires permissions that I am not willing to give, so I use a hand-hack to auto-format
;;     with Ruff on save
(defun format-current-buffer-with-ruff ()
  (interactive)
  "Format current buffer with Ruff."
  (call-process "ruff" nil nil nil "format" (buffer-file-name))
  (revert-buffer-with-fine-grain :ignore-auto :noconfirm))
(if (eq (and (eq system-type 'darwin) (call-process "which" nil nil nil "ruff")) 0)
    (add-hook 'python-mode-hook (lambda () (
         add-hook 'after-save-hook 'format-current-buffer-with-ruff nil t)))
  ())

;; Fortran mode(s)

(setq f90-program-indent 2)
(setq f90-continuation-indent 2)
(setq f90-type-indent 2)
(setq f90-structure-indent 4)
(setq f90-if-indent 4)
(setq f90-do-indent 4)
(add-hook 'f90-mode-hook (lambda () (define-key f90-mode-map "\C-j" 'backward-word)))

;; Web modes (HTML+, CSS, JavaScript, etc.)

(add-hook 'mhtml-mode-hook (lambda () (set-fill-column 119)))
(add-hook 'js-mode-hook (lambda () (set-fill-column 79)
                                   (setq ac-user-dictionary
                                         '("console"
                                           "display"
                                           "forEach"
                                           "indexOf"
                                           "innerHTML"
                                           "lastIndexOf"
                                           "toLowerCase"
                                           "toUpperCase"))))
(add-hook 'css-mode-hook (lambda () (set-fill-column 79)))
(add-to-list 'ac-modes 'mhtml-mode)

;; LaTeX mode

(add-hook 'latex-mode-hook (lambda () (set-fill-column 119)))
(add-to-list 'ac-modes 'latex-mode)

;; Org mode

(add-hook 'org-mode-hook (lambda () (define-key org-mode-map "\C-j" 'backward-word)))
(add-to-list 'ac-modes 'org-mode)

;; Custom major mode for git commit messages

(define-derived-mode gitcommit-mode fundamental-mode
  "git-commit" "Major mode for editing git commit messages."
  (setq comment-start-skip "#")
  (setq comment-start "# ")
  (setq comment-end "")
  (modify-syntax-entry ?# "<")
  (modify-syntax-entry ?\n ">")
  (font-lock-add-keywords 'gitcommit-mode '(("\\`.*$" . font-lock-type-face)))
)
(add-to-list 'auto-mode-alist '("COMMIT_EDITMSG" . gitcommit-mode))
(add-hook 'gitcommit-mode-hook 'font-lock-fontify-buffer)
(add-to-list 'ac-modes 'gitcommit-mode)

;; Custom major mode for gitignore files

(define-derived-mode gitignore-mode fundamental-mode
  "gitignore" "Major mode for editing gitignore files."
  (setq comment-start-skip "#")
  (setq comment-start "# ")
  (setq comment-end "")
  (modify-syntax-entry ?# "<")
  (modify-syntax-entry ?\n ">")
)
(add-to-list 'auto-mode-alist '(".gitignore" . gitignore-mode))
(add-hook 'gitignore-mode-hook 'font-lock-fontify-buffer)
(add-to-list 'ac-modes 'gitignore-mode)

;; Custom major mode for markdown files

(define-derived-mode markdown-mode fundamental-mode
  "markdown" "Major mode for editing markdown files."
  (font-lock-add-keywords 'markdown-mode '(("^#.*$" . font-lock-keyword-face)))
  (font-lock-add-keywords 'markdown-mode '(("^##.*$" . font-lock-type-face)))
  (font-lock-add-keywords 'markdown-mode '(("^###.*$" . font-lock-variable-name-face)))
)
(add-to-list 'auto-mode-alist '("\\.[Mm][Dd]\\'" . markdown-mode))
(add-hook 'markdown-mode-hook 'font-lock-fontify-buffer)
(add-hook 'markdown-mode-hook (lambda () (set-fill-column 119)))
(add-to-list 'ac-modes 'markdown-mode)

;; Custom major mode for apptainer def files
(define-derived-mode apptainerdef-mode prog-mode "apptainerdef"
  "Major mode for Apptainer def files."
  (setq comment-start-skip "#")
  (setq comment-start "# ")
  (setq comment-end "")
  (modify-syntax-entry ?# "<")
  (modify-syntax-entry ?\n ">")
  (font-lock-add-keywords 'apptainerdef-mode
                          '(("^BootStrap:*" . font-lock-preprocessor-face)
                            ("^From:*" . font-lock-preprocessor-face)
                            ("^%arguments$" . font-lock-type-face)
                            ("^%environment$" . font-lock-type-face)
                            ("^%files$" . font-lock-type-face)
                            ("^%help$" . font-lock-type-face)
                            ("^%labels$" . font-lock-type-face)
                            ("^%post$" . font-lock-type-face)
                            ("^%runscript$" . font-lock-type-face)
                            ("^%setup$" . font-lock-type-face)
                            ("^%startscript$" . font-lock-type-face)
                            ("^%test$" . font-lock-type-face)
                            ))
  )
(add-to-list 'auto-mode-alist '("\\.def\\'" . apptainerdef-mode))
(add-hook 'apptainerdef-mode-hook 'font-lock-fontify-buffer)

;; Make my custom themes discoverable

(setq custom-theme-directory (concat (file-name-directory (or load-file-name (buffer-file-name))) "themes"))

;; Customize appearance

(unless (display-graphic-p) (menu-bar-mode -1))

;; Load local configuration file if any

(load "~/.emacs_local" 1)
