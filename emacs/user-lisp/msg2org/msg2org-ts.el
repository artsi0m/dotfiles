;; -*- lexical-binding: t; -*-

(defun my-xmpp-msg-to-org-ts (beg end)
  (interactive "r")
  (let ((end-m (copy-marker end)))
    (unwind-protect
	(save-excursion
	  (goto-char beg)
	  (while (re-search-forward
		  (rx
		   (opt "🔒")
		   (group-n 1 (regexp org-ts-regexp-inactive))
		   " "
		   (group-n 2 (seq "<" (one-or-more (not (any ">"))) ">"))
		   " "
		   (group-n 3 (seq (one-or-more nonl))))
		  end-m t)
	    (replace-match
	     (format "%s %s"
		     (match-string 1)
		     (match-string 3)))))
      (set-marker end-m nil))))

(defun my-xmpp-2-msgs-to-org-clock-entry (beg end)
  "Format the pair of to msgs to org-heading with clock entry "
  (interactive "r")
  (let ((end-m (copy-marker end)))
    (unwind-protect
	(save-excursion
	  (goto-char beg)
	  (while (re-search-forward
		  (rx
		   (opt "🔒")
		   (group-n 1  (regexp org-ts-regexp-inactive))
		   " "
		   (group-n 2 (seq "<" (one-or-more (not (any ">"))) ">"))
		   " "
		   (group-n 3 (seq (one-or-more nonl)))
		   "\n"
		   (opt "🔒")
		   (group-n 4 (regexp org-ts-regexp-inactive))
		   " "
		   (group-n 5 (seq "<" (one-or-more (not (any ">"))) ">"))
		   (group-n 6 (seq (one-or-more nonl))))
		  end-m t)
	    (replace-match
	     (format "* %s\n:LOGBOOK:\nCLOCK: %s--%s\n:END:\n%s\n%s"
		     (match-string 3)
		     (match-string 1)
		     (match-string 4)
		     (match-string 2)
		     (match-string 6)))))
      (set-marker end-m nil))))
