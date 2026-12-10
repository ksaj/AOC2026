(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)
(with-open-file (d10-input (merge-pathnames "main10.txt" *load-truename*))
  (format t "Part 1: ~D~%"
          (reduce #'* (d10-read-regions d10-input) :key #'d10-minimum-moves)))
