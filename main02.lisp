(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

(defun d02-rearranged-distance (d02-program)
  (if (zerop (length d02-program))
      0
      (+ (* 6 (1- (length d02-program)))
         (d02-distance
          (string (find-if (lambda (d02-color)
                            (find d02-color d02-program))
                          "oygbvr"))))))

(with-open-file (d02-input (merge-pathnames "main02.txt" *load-truename*))
  (let ((d02-program (read-line d02-input nil "")))
    (format t "Part 1: ~a~%Part 2: ~a~%"
            (d02-distance d02-program)
            (d02-rearranged-distance d02-program))))

(finish-output *standard-output*)
