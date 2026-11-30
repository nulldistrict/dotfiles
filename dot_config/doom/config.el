;;; config.el -*- lexical-binding: t; -*-

;; ------------------------------------------------------------
;; General
;; ------------------------------------------------------------

(setq user-full-name "Eren Kaplan")

(setq doom-theme 'streetlight)
(setq display-line-numbers-type 'relative)
(setq confirm-kill-emacs nil)

(setq-default
 tab-width 4
 indent-tabs-mode nil)


;; ------------------------------------------------------------
;; Font
;; ------------------------------------------------------------

(setq doom-font
      (font-spec :family "IBM Plex Mono" :size 14))


;; ------------------------------------------------------------
;; UI
;; ------------------------------------------------------------

(setq doom-modeline-height 24)
(setq fancy-splash-image nil)


;; ------------------------------------------------------------
;; Org
;; ------------------------------------------------------------

(setq org-directory "~/notes/org/")

;; Make sure the note directories exist.
(dolist (dir '("~/notes/org/agenda/"
               "~/notes/org/roam/"
               "~/notes/org/roam/reference/"))
  (make-directory (expand-file-name dir) t))

(after! org
  (setq org-startup-indented t
        org-hide-emphasis-markers t
        org-pretty-entities t
        org-log-done 'time

        org-agenda-span 'week
        org-agenda-start-on-weekday 1

        org-agenda-files
        '("~/notes/org/agenda/")

        org-default-notes-file
        "~/notes/org/agenda/inbox.org"

        org-todo-keywords
        '((sequence
           "TODO(t)"
           "NEXT(n)"
           "WAIT(w@)"
           "|"
           "DONE(d!)"
           "CANCELLED(c@)"))))

;; Habit tracking in the agenda; Doom empties org-modules, so add it back.
(after! org
  (add-to-list 'org-modules 'org-habit))


;; ------------------------------------------------------------
;; Org Capture
;; ------------------------------------------------------------

(after! org
  (setq org-capture-templates
        '(("t" "Task" entry
           (file "~/notes/org/agenda/inbox.org")
           "* TODO %?\n  %U\n")

          ("n" "Quick note" entry
           (file "~/notes/org/agenda/inbox.org")
           "* %?\n  %U\n")

          ("j" "Journal" entry
           (file+datetree "~/notes/org/agenda/journal.org")
           "* %<%H:%M> %?\n")

          ("s" "Someday" entry
           (file "~/notes/org/agenda/someday.org")
           "* TODO %?\n  %U\n"))))


;; ------------------------------------------------------------
;; Org-roam
;; ------------------------------------------------------------

(after! org-roam
  (setq org-roam-directory
        (file-truename "~/notes/org/roam/"))

  ;; Keep the database out of the notes directory.
  ;; The generated database does not need to be synced/backed up.
  (setq org-roam-db-location
        (expand-file-name "org-roam.db" doom-cache-dir))

  (setq org-roam-capture-templates
        '(("d" "Default" plain
           "%?"
           :target
           (file+head
            "%<%Y%m%d%H%M%S>-${slug}.org"
            "#+title: ${title}\n#+date: %U\n\n")
           :unnarrowed t)

          ("r" "Reference" plain
           "* Source\n%?\n\n* Notes\n"
           :target
           (file+head
            "reference/%<%Y%m%d%H%M%S>-${slug}.org"
            "#+title: ${title}\n#+date: %U\n#+filetags: :reference:\n\n")
           :unnarrowed t)))

  (org-roam-db-autosync-mode 1))

;; Technical note templates, appended after d/r.
(after! org-roam
  (dolist (template
           '(("m" "HTB machine" plain
              "* Recon\n%?\n\n* Foothold\n\n* Privilege escalation\n\n* Lessons learned\n"
              :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                                 "#+title: ${title}\n#+date: %U\n#+filetags: :htb:\n\n")
              :unnarrowed t)
             ("a" "Tool" plain
              "* What it does\n%?\n\n* Install\n\n* Common commands\n\n* References\n"
              :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                                 "#+title: ${title}\n#+date: %U\n#+filetags: :tool:\n\n")
              :unnarrowed t)))
    (add-to-list 'org-roam-capture-templates template t)))


;; ------------------------------------------------------------
;; Second Brain (PARA + CODE)
;; ------------------------------------------------------------
;; Projects:  ~/notes/org/agenda/projects.org (top-level heading per project)
;; Areas:     ~/notes/org/agenda/areas.org
;; Resources: ~/notes/org/roam/
;; Archive:   ~/notes/org/agenda/archive/
;; org-agenda-files lists agenda/ as a directory; Org does not descend into
;; subdirectories, so agenda/archive/ stays out of the agenda.
;;
;; Weekly review (SPC o A w):
;;   1. Empty the inbox: refile or delete every item.
;;   2. Review projects: archive done ones, every active project has a NEXT.
;;   3. Scan areas.
;;   4. Link orphan roam notes to a hub.
;;   5. Pick one note to turn into output.

(after! org
  ;; Archived subtrees go to agenda/archive/<file>_archive.
  (setq org-archive-location "~/notes/org/agenda/archive/%s_archive::")

  (add-to-list 'org-capture-templates
               '("p" "Project" entry
                 (file "~/notes/org/agenda/projects.org")
                 "* %^{Project}\nDEADLINE: %^{Deadline}t\nOutcome: %^{Outcome}\n** NEXT %^{First next action}\n%?")
               t))

(after! org-agenda
  ;; A project is a top-level heading in projects.org; without a NEXT it is stuck.
  (setq org-stuck-projects
        '("+LEVEL=1+CATEGORY=\"projects\"/-DONE-CANCELLED" ("NEXT") nil ""))

  (add-to-list 'org-agenda-custom-commands
               '("w" "Weekly review"
                 ((agenda "" ((org-agenda-span 'week)))
                  (tags "LEVEL=1"
                        ((org-agenda-files '("~/notes/org/agenda/inbox.org"))
                         (org-agenda-overriding-header "Inbox: to refile")))
                  (todo "NEXT"
                        ((org-agenda-overriding-header "Next actions")))
                  (stuck ""
                         ((org-agenda-overriding-header "Stuck projects")))))
               t))

(after! org-roam
  (dolist (template
           '(("q" "Question" plain
              "* Why it matters\n%?\n\n* Current thinking\n\n* Related\n"
              :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                                 "#+title: ${title}\n#+date: %U\n#+filetags: :question:\n\n")
              :unnarrowed t)
             ("h" "Hub" plain
              "* Overview\n%?\n\n* Notes\n\n* Open questions\n"
              :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                                 "#+title: ${title}\n#+date: %U\n#+filetags: :hub:\n\n")
              :unnarrowed t)
             ("p" "Person" plain
              "* Who\n%?\n\n* Key ideas\n\n* Works\n"
              :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                                 "#+title: ${title}\n#+date: %U\n#+filetags: :person:\n\n")
              :unnarrowed t)))
    (add-to-list 'org-roam-capture-templates template t)))


;; ------------------------------------------------------------
;; Eglot / LSP
;; ------------------------------------------------------------

(after! eglot
  (setq eglot-autoshutdown t))


;; ------------------------------------------------------------
;; RSS
;; ------------------------------------------------------------

(after! elfeed-org
  (setq rmh-elfeed-org-files
        (list (expand-file-name "elfeed.org" org-directory))))


;; ------------------------------------------------------------
;; Hugo
;; ------------------------------------------------------------

(use-package! easy-hugo
  :commands (easy-hugo easy-hugo-menu)
  :init
  (setq easy-hugo-no-help t
        easy-hugo-previewtime "300"
        ;; The Hugo site lives one level down in the blog project.
        easy-hugo-basedir "~/Projects/nulldistrict-blog/nulldistrict.github.io/"
        easy-hugo-url "https://nulldistrict.github.io/"
        ;; Posts are page bundles under content/posts (easy-hugo defaults to content/post).
        easy-hugo-postdir "content/posts")
  :config
  (easy-hugo-enable-menu))

;; Every post is a page bundle: content/posts/<slug>/index.md.
;; easy-hugo's own list only shows files directly in the post directory,
;; so these two commands handle the bundles.
(defun +hugo/new-post (slug)
  "Create the page-bundle post content/posts/SLUG/index.md with `hugo new'."
  (interactive "sPost slug: ")
  (require 'easy-hugo)
  (easy-hugo-newpost (concat slug "/index.md")))

(defun +hugo/find-post ()
  "Open a page-bundle post, most recently changed first."
  (interactive)
  (require 'easy-hugo)
  (let* ((dir (expand-file-name easy-hugo-postdir easy-hugo-basedir))
         (posts (seq-filter
                 (lambda (name)
                   (file-exists-p (expand-file-name "index.md" (expand-file-name name dir))))
                 (directory-files dir nil "\\`[^._]")))
         (mtime (lambda (name)
                  (file-attribute-modification-time
                   (file-attributes (expand-file-name "index.md" (expand-file-name name dir))))))
         (sorted (sort posts (lambda (a b) (time-less-p (funcall mtime b) (funcall mtime a))))))
    (unless sorted (user-error "No posts in %s" dir))
    (find-file (expand-file-name
                "index.md"
                (expand-file-name (completing-read "Post: " sorted nil t) dir)))))

(map! :leader
      (:prefix ("o h" . "hugo")
       :desc "Easy Hugo" "h" #'easy-hugo
       :desc "Hugo menu" "m" #'easy-hugo-menu
       :desc "New post (bundle)" "n" #'+hugo/new-post
       :desc "Find post" "f" #'+hugo/find-post))


;; ------------------------------------------------------------
;; Magit
;; ------------------------------------------------------------

(map! :leader
      :desc "Magit status"
      "g g" #'magit-status)

;; ------------------------------------------------------------
;; Matrix
;; ------------------------------------------------------------

(use-package! ement
    :commands (ement-connect
		ement-list-rooms
		ement-view-room)
    :init
    (setq ement-save-sessions t))


;; Graph view of the roam notes in the browser (M-x org-roam-ui-mode).
(use-package! org-roam-ui
  :after org-roam
  :commands org-roam-ui-mode)

;; EPUB reader.
(use-package! nov
  :mode ("\\.epub\\'" . nov-mode))
