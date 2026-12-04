(load (merge-pathnames "lib.lisp" *load-truename*)
      :verbose nil :print nil)

;; *--o--*--o--*--o--*

(defun d04-minimum-period (d04-barcode)
  (let* ((d04-masks
           (map 'list
                (lambda (d04-color)
                  (d03-row-mask d04-barcode d04-color))
                "roygbv"))
         (d04-known (reduce #'logior d04-masks))
         (d04-conflicts
           (loop for d04-gap from 1 below (length d04-barcode)
                 when (some
                       (lambda (d04-mask)
                         (logtest d04-mask
                                  (ash (logxor d04-known d04-mask)
                                       (- d04-gap))))
                       d04-masks)
                   sum (ash 1 d04-gap))))
    (loop for d04-period from 1
          unless (loop for d04-gap from d04-period
                       below (length d04-barcode) by d04-period
                       thereis (logbitp d04-gap d04-conflicts))
            return d04-period)))

(with-open-file (d04-input
                 (merge-pathnames "main04.txt" *load-truename*))
  (format t "Part 1: ~a~%"
          (loop for d04-line = (read-line d04-input nil nil)
                while d04-line
                unless (zerop (length d04-line))
                  sum (d04-minimum-period d04-line))))

(finish-output *standard-output*)
