;; *--o--*--o--*--o--*

(defun d01-frequencies (d01-input)
  (let ((d01-counts (make-hash-table))
        (*read-eval* nil))
    (loop for d01-id = (read d01-input nil nil)
          while d01-id
          do (incf (gethash d01-id d01-counts 0)))
    d01-counts))

(defun d01-top-three-product (d01-counts &optional (d01-better #'>))
  (let ((d01-top (make-array 3 :initial-element nil)))
    (assert (>= (hash-table-count d01-counts) 3))
    (maphash
     (lambda (d01-id d01-count)
       (let ((d01-entry (cons d01-id d01-count)))
         (loop for d01-i below 3
               while d01-entry
               when (or (null (aref d01-top d01-i))
                        (funcall d01-better (cdr d01-entry)
                                 (cdr (aref d01-top d01-i))))
                 do (rotatef d01-entry (aref d01-top d01-i)))))
     d01-counts)
    (reduce #'* d01-top :key #'car)))

;; *-o-*-o-*-o-*

(defun d02-distance (d02-program)
  (loop with d02-previous = 0
        for d02-color across d02-program
        for d02-next = (position d02-color "roygbv")
        count (<= d02-next d02-previous) into d02-wraps
        do (setf d02-previous d02-next)
        finally (return (+ (* 6 d02-wraps) d02-previous))))

;; *--o--*--o--*--o--*

(defun d03-row-mask (d03-row &optional (d04-character #\#))
  (loop for d03-cell across d03-row
        for d03-column from 0
        when (char= d03-cell d04-character)
          sum (ash 1 d03-column)))

(defun d03-count-squares (d03-rows)
  (let* ((d03-width (reduce #'max d03-rows
                           :key #'integer-length :initial-value 0))
         (d03-stride (* 2 d03-width))
         (d03-limit (1- (min d03-width (length d03-rows))))
         (d03-forest
           (loop for d03-row across d03-rows
                 for d03-y from 0
                 sum (ash d03-row (* d03-y d03-stride))))
         (d03-aligned 0)
         (d03-rotated 0))
    (loop for d03-a from 1 to d03-limit
          do (loop for d03-b from 0 to (- d03-limit d03-a)
                   for d03-u = (+ d03-a (* d03-b d03-stride))
                   for d03-v = (- (* d03-a d03-stride) d03-b)
                   for d03-pair = (logand d03-forest
                                          (ash d03-forest (- d03-u)))
                   for d03-count = (logcount
                                    (logand d03-pair
                                            (ash d03-pair (- d03-v))))
                   do (if (zerop d03-b)
                          (incf d03-aligned d03-count)
                          (incf d03-rotated d03-count))))
    (values d03-aligned (+ d03-aligned d03-rotated))))

;; *--o--*--o--*--o--*

(defun d04-minimum-period (d04-barcode)
  (let* ((d04-masks (map 'list (lambda (d04-color)
                               (d03-row-mask d04-barcode d04-color))
                         "roygbv"))
         (d04-known (reduce #'logior d04-masks))
         (d04-conflicts
           (loop for d04-gap from 1 below (length d04-barcode)
                 when (some (lambda (d04-mask)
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
