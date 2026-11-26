;;; packages.el -*- lexical-binding: t; no-byte-compile: t; -*-

(package! easy-hugo)
(package! ement)

;; Use the prebuilt pdf-tools (with epdfinfo) when Emacs provides one, e.g. Nix on molly.
(package! pdf-tools :built-in 'prefer)

(package! org-roam-ui)
(package! nov)
