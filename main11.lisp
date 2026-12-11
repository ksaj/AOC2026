(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)
(with-open-file (d11-input (merge-pathnames "main11.txt" *load-truename*))
  (format t "Part 1: ~D~%" (d11-affine-path (d11-read-program d11-input) 2026)))
