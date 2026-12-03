(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

(with-open-file (d03-input
                 (merge-pathnames "main03.txt" *load-truename*))
  (let ((d03-rows
          (coerce (loop for d03-line = (read-line d03-input nil nil)
                        while d03-line
                        collect (d03-row-mask d03-line))
                  'vector)))
    (multiple-value-bind (d03-aligned d03-total)
        (d03-count-squares d03-rows)
      (format t "Part 1: ~a~%Part 2: ~a~%"
              d03-aligned d03-total))))

(finish-output *standard-output*)

