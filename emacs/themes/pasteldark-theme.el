;; -*- lexical-binding: nil; -*-
;;
;; A dark theme with pastel-ish colors.
;;
;; Copyright (c) 2026 Institut des Géosciences de l'Environnement, Grenoble.
;;
;; License: BSD 3-Clause "New" or "Revised" License (BSD-3-Clause).

(deftheme pasteldark
  "A dark theme with pastel-ish colors")

(custom-theme-set-faces
 'pasteldark
 '(default ((t (:family "default" :foundry "default" :width normal :height 1 :weight normal :slant normal :underline nil :overline nil :extend nil :strike-through nil :box nil :inverse-video nil :foreground "#fffff0" :background "#333333" :stipple nil :inherit nil))))
 '(minibuffer-prompt ((t (:foreground "#ff7f50"))))
 '(region ((t (:extend t :background "#483d8b"))))
 '(trailing-whitespace ((t (:background "#e6e6fa"))))
 '(font-lock-builtin-face ((t (:foreground "#b4c3dc"))))
 '(font-lock-comment-delimiter-face ((default (:inherit (font-lock-comment-face)))))
 '(font-lock-comment-face ((t (:foreground "#66cdaa"))))
 '(font-lock-constant-face ((t (:foreground "#afeeee"))))
 '(font-lock-doc-face ((t (:foreground "#deb887"))))
 '(font-lock-doc-markup-face ((t (:inherit (font-lock-constant-face)))))
 '(font-lock-function-call-face ((t (:inherit (font-lock-function-name-face)))))
 '(font-lock-function-name-face ((t (:foreground "#ff7f50"))))
 '(font-lock-keyword-face ((t (:foreground "#dda0dd"))))
 '(font-lock-preprocessor-face ((t (:inherit (font-lock-builtin-face)))))
 '(font-lock-property-name-face ((t (:inherit (font-lock-variable-name-face)))))
 '(font-lock-property-use-face ((t (:inherit (font-lock-property-name-face)))))
 '(font-lock-string-face ((t (:foreground "#f0e68c"))))
 '(font-lock-type-face ((t (:foreground "#90ee90"))))
 '(font-lock-variable-name-face ((t (:foreground "#ffe4b5"))))
 '(font-lock-variable-use-face ((t (:inherit (font-lock-variable-name-face)))))
 '(mode-line ((t (:background "#555555"))))
 )

(provide-theme 'pasteldark)
