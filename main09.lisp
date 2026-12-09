(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

(with-open-file (d09-input (merge-pathnames "main09.txt" *load-truename*))
  (format t "Part 1: ~d~%" (d09-print-time (d09-repair (d09-read-board d09-input)))))
(finish-output *standard-output*)
