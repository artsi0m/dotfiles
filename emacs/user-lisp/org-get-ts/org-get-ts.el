;; -*- lexical-binding: t; -*-

;; [2026-12-17 Thu 23:44]
;; (xr org-ts-regexp-inactive)
;; =>
;; (seq "[" (group (= 4 digit) "-" (= 2 digit) "-" (= 2 digit) (opt " " (*? nonl))) "]")

(defconst org-get-ts-regexp-inactive
  (rx "[" (= 4 digit) "-" (= 2 digit) "-" (= 2 digit)
                  (opt " " (*? nonl)) "]")
  "`org-ts-regexp-inactive' without the groups")


(defun org-get-ts-to-duration (lately earlier)
  (org-duration-from-minutes (/ (- (org-time-string-to-seconds lately)
				   (org-time-string-to-seconds earlier))
				60)))

(defun org-get-ts-add-duration (beg end)
  "Append duration into to existing timestamps
  Please do not select CLOCK: string in the same region, behaves badly"
  (interactive "r")
  (let ((input (buffer-substring-no-properties beg end)))
    (replace-region-contents
     beg end
     (lambda ()
       (replace-regexp-in-string
	(rx ;; groups start from 2 because org-ts-regexp-inactive uses
	 ;; 1 group itself
	 (group-n 2 (regexp org-ts-regexp-inactive))
	 "--"
	 (group-n 3 (regexp org-ts-regexp-inactive)))
	(lambda (_)
	  (let ((first-ts (match-string 2 input))
		(second-ts (match-string 3 input)))
	    (format "%s--%s => %s"
		    first-ts
		    second-ts
		    (save-match-data
		      (org-get-ts-to-duration second-ts first-ts)))))
	input)))))

(defun org-get-ts-to-kill-ring (beg end)
  (interactive "r")
  (let ((input (buffer-substring-no-properties beg end)))
    (when (string-match org-ts-regexp-inactive input)
      (kill-new (match-string 0 input)))))
