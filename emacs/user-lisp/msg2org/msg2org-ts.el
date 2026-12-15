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

(defun my-org-timestamps-to-duration (lately earlier)
  (org-duration-from-minutes (/ (- (org-time-string-to-seconds lately)
				   (org-time-string-to-seconds earlier))
				60)))

(defun my-xmpp-2-msgs-to-org-clock-entry (beg end)
  "Format the pair of to msgs to org-heading with clock entry "
  (interactive "r")
  (let ((input (buffer-substring-no-properties beg end)))
    (replace-region-contents
     beg end
     (lambda ()
       (replace-regexp-in-string
        (rx
         (opt "🔒")
         (group-n 1 "[" (= 4 digit) "-" (= 2 digit) "-" (= 2 digit)
                  (opt " " (*? nonl)) "]")
         " "
         (group-n 2 "<" (+ (not (any ">"))) ">")
         " "
         (group-n 3 (+ nonl))
         "\n"
         (opt "🔒")
         (group-n 4 "[" (= 4 digit) "-" (= 2 digit) "-" (= 2 digit)
                  (opt " " (*? nonl)) "]")
         " "
         (group-n 5 "<" (+ (not (any ">"))) ">")
         (group-n 6 (+ nonl))
         "\n")
        (lambda (_)
          (let ((title     (match-string 3 input))
                (first-ts  (match-string 1 input))
                (second-ts (match-string 4 input))
                (xmpp-addr (match-string 2 input))
                (xmpp-msg  (match-string 6 input)))
            (format "* %s\n:LOGBOOK:\nCLOCK: %s--%s =>  %s \n:END:\n%s\n%s"
                    title
                    first-ts
                    second-ts
                    (save-match-data
                      (my-org-timestamps-to-duration second-ts first-ts))
                    xmpp-addr
                    xmpp-msg)))
        input)))))
