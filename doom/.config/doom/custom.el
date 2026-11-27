(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(org-agenda-files
   '("/run/media/bashbunni/mememe/more-org/org/2026/tailscale.org"
     "/run/media/bashbunni/mememe/more-org/org/september.org"))
 '(package-selected-packages
   '(flycheck-plantuml go-dlv gptel pbcopy plantuml-mode xclip)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(after! elfeed
  (setq elfeed-search-filter "@12-month-ago"))
