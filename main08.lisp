(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

(with-open-file (d08-input (merge-pathnames "main08.txt" *load-truename*))
  (multiple-value-bind (d08-seed d08-start d08-length)
      (d08-read-parameters d08-input)
    (format t "Part 1: ~a~%" (d08-password d08-seed d08-start d08-length))))

(finish-output *standard-output*)
