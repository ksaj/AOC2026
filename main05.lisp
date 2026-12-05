(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; *--o--*--o--*--o--*

(with-open-file (d05-input
                 (merge-pathnames "main05.txt" *load-truename*))
  (format t "Part 1: ~a~%"
          (d05-mask-sum (d05-reachable (d05-buttons d05-input) 3))))

(finish-output *standard-output*)
