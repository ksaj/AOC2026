(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

(with-open-file (d07-input (merge-pathnames "main07.txt" *load-truename*))
  (let ((d07-position (d07-locate (d07-read-locations d07-input))))
    (format t "Part 1: ~a,~a~%"
            (realpart d07-position) (imagpart d07-position))))

(finish-output *standard-output*)
