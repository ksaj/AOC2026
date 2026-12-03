(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

(with-open-file (d01-input (merge-pathnames "main01.txt" *load-truename*))
  (let ((d01-counts (d01-frequencies d01-input)))
    (format t "Part 1: ~a~%Part 2: ~a~%"
            (d01-top-three-product d01-counts #'>)
            (d01-top-three-product d01-counts #'<))))

(finish-output *standard-output*)

