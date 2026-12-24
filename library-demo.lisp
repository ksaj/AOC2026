(load (merge-pathnames "lib.lisp" *load-truename*) :verbose nil :print nil)

;; An original indicator-panel inspection example.
;; The forest, the barcode, the microwave and the maze are all on duty.
(defun demo-compatible-p (demo-row demo-period)
  (let ((demo-known (make-array demo-period :initial-element nil)))
    (loop for demo-colour across demo-row for demo-x from 0
          when (find demo-colour "roygbv")
            do (let* ((demo-slot (mod demo-x demo-period))
                      (demo-old (aref demo-known demo-slot)))
                 (when (and demo-old (char/= demo-old demo-colour))
                   (return-from demo-compatible-p nil))
                 (setf (aref demo-known demo-slot) demo-colour)))
    t))

(with-open-file (demo-input (merge-pathnames "library-demo.txt" *load-truename*))
  (let* ((demo-rows (loop for demo-row = (read-line demo-input nil nil)
                         while demo-row collect demo-row))
         (demo-width (length (first demo-rows)))
         (demo-stride (1+ demo-width))
         (demo-period 3))
    (assert (and demo-rows (plusp demo-width)
                 (every (lambda (demo-row)
                          (and (= (length demo-row) demo-width)
                               (every (lambda (demo-cell) (find demo-cell "roygbv?"))
                                      demo-row)))
                        demo-rows)))
    (loop for demo-row in demo-rows for demo-y from 1
          do (format t "Row ~d: minimum period ~d; period ~d compatible: ~:[no~;yes~]~%"
                     demo-y (d04-minimum-period demo-row) demo-period
                     (demo-compatible-p demo-row demo-period)))
    (let ((demo-indices (d05-bit-indices
                         (d10-region-mask demo-rows #\? demo-stride))))
      (format t "Unreadable indicators:")
      (if demo-indices
          (dolist (demo-index demo-indices)
            (multiple-value-bind (demo-y demo-x) (floor demo-index demo-stride)
              (format t " (~d,~d)" demo-x demo-y)))
          (format t " none"))
      (terpri))))
(finish-output *standard-output*)
