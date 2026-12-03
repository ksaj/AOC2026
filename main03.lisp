;; *-o-*-o-*-o-*

(defun d03-row-mask (d03-row)
  (loop for d03-cell across d03-row
        for d03-column from 0
        when (char= d03-cell #\#)
          sum (ash 1 d03-column)))

(defun d03-count-squares (d03-rows)
  (loop for d03-upper below (length d03-rows)
        sum (loop for d03-lower from (1+ d03-upper)
                  below (length d03-rows)
                  for d03-common = (logand (aref d03-rows d03-upper)
                                           (aref d03-rows d03-lower))
                  sum (logcount
                       (logand d03-common
                               (ash d03-common
                                    (- d03-upper d03-lower)))))))

(with-open-file (d03-input
                 (merge-pathnames "main03.txt" *load-truename*))
  (let ((d03-rows
          (coerce (loop for d03-line = (read-line d03-input nil nil)
                        while d03-line
                        collect (d03-row-mask d03-line))
                  'vector)))
    (format t "Part 1: ~a~%" (d03-count-squares d03-rows))))

(finish-output *standard-output*)
