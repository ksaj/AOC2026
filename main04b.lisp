(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; «·°*·o·*°·«<|>»·°*·o·*°·»

(with-open-file (d04-input
                 (merge-pathnames "main04.txt" *load-truename*))
  (let ((d04-lines
          (loop for d04-line = (read-line d04-input nil nil)
                while d04-line
                unless (zerop (length d04-line))
                  collect d04-line)))
    (format t "Part 1: ~a~%Part 2: ~a~%"
            (reduce #'+ d04-lines :key #'d04-minimum-period)
            (d04-minimum-period (format nil "~{~a~}" d04-lines)))))

(finish-output *standard-output*)
