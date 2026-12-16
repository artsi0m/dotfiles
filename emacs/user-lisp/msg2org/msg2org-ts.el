;; -*- lexical-binding: t; -*-

(require 'org)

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

(defun my-org-ts-add-duration (beg end)
  (interactive "r")
  (let ((input (buffer-substring-no-properties beg end)))
    (replace-region-contents
     beg end
     (lambda ()
       (replace-regexp-in-string
	(rx
	 (group-n 1 "[" (= 4 digit) "-" (= 2 digit) "-" (= 2 digit)
                  (opt " " (*? nonl)) "]")
	 "--"
	 (group-n 2 "[" (= 4 digit) "-" (= 2 digit) "-" (= 2 digit)
                  (opt " " (*? nonl)) "]"))
	(lambda (_)
	  (let ((first-ts (match-string 1 input))
		(second-ts (match-string 2 input)))
	    (format "%s--%s => %s"
		    first-ts
		    second-ts
		    (save-match-data
		      (my-org-timestamps-to-duration second-ts first-ts)))))
	input)))))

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
          (let ((xmpp-1-msg     (match-string 3 input))
                (first-ts  (match-string 1 input))
                (second-ts (match-string 4 input))
                (xmpp-addr (match-string 2 input))
                (xmpp-2-msg  (match-string 6 input)))
            (format "* xmpp2org\n:LOGBOOK:\nCLOCK: %s--%s =>  %s \n:END:\n%s\n%s\n%s\n"
                    first-ts
                    second-ts
                    (save-match-data
                      (my-org-timestamps-to-duration second-ts first-ts))
                    xmpp-addr
		    xmpp-1-msg
                    xmpp-2-msg)))
        input)))))
