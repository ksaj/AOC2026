;; Recover a character from its ancestry, not from an expanded string.
;; I eventually reread the instructions, largely out of curiosity.
(defun d08-character (d08-seed d08-position)
  (loop with d08-size = (length d08-seed)
        while (> d08-position d08-size)
        do (let* ((d08-q (- d08-position d08-size))
                  (d08-n (floor (1+ (isqrt (- (* 8 d08-q) 7))) 2)))
             (setf d08-position
                   (- (+ (* 2 d08-n)
                         (/ (* d08-n (1- d08-n)) 2))
                      d08-q)))
        finally
           (return (char d08-seed (1- d08-position)))))

(defun d08-password (d08-seed d08-start d08-length)
  (coerce (loop for d08-position from d08-start below (+ d08-start d08-length)
                collect (d08-character d08-seed d08-position))
          'string))

(with-open-file (d08-input (merge-pathnames "main08.txt" *load-truename*))
  (let ((d08-seed (string-trim '(#\Space #\Tab #\Return)
                               (subseq (read-line d08-input) 5)))
        (d08-start (parse-integer (subseq (read-line d08-input) 15)))
        (d08-length (parse-integer (subseq (read-line d08-input) 16))))
    (format t "Part 1: ~a~%" (d08-password d08-seed d08-start d08-length))))

(finish-output *standard-output*)
