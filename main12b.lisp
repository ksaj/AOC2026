(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)
(with-open-file (d12-input (merge-pathnames "main12.txt" *load-truename*))
  (format t "Part 1: ~a~%" (d12-workshop-distance (d12-read-rooms d12-input))))

(format t "Part 2: No additional computation. Merry Christmas!~%")
