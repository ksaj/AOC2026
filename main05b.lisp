(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; *--o--*--o--*--o--*

(with-open-file (d05-input
                 (merge-pathnames "main05.txt" *load-truename*))
  (let ((d05-keys (d05-buttons d05-input)))
    (format t "Part 1: ~a~%Part 2: ~a~%"
            (d05-mask-sum (d05-reachable d05-keys 3))
            (d05-mask-sum (d05-reachable d05-keys nil 9999)))))

(finish-output *standard-output*)
