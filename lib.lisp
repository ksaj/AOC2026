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

;; *--o--*--o--*--o--*

(defun d05-button (d05-label)
  (cond ((string= d05-label "oct")
         (lambda (d05-n) (parse-integer (format nil "~O" d05-n))))
        ((string= d05-label "bksp")
         (lambda (d05-n) (floor d05-n 10)))
        ((char= (char d05-label 0) #\*)
         (let ((d05-a (parse-integer d05-label :start 1)))
           (lambda (d05-n) (* d05-n d05-a))))
        ((char= (char d05-label 0) #\/)
         (let ((d05-a (parse-integer d05-label :start 1)))
           (lambda (d05-n) (floor d05-n d05-a))))
        ((search "->" d05-label)
         (assert (= (length d05-label) 4))
         (let ((d05-a (char d05-label 0))
               (d05-b (char d05-label 3)))
           (lambda (d05-n)
             (parse-integer
              (substitute d05-b d05-a (format nil "~D" d05-n))))))
        (t
         (let ((d05-a (parse-integer d05-label))
               (d05-scale (expt 10 (length d05-label))))
           (lambda (d05-n) (+ (* d05-n d05-scale) d05-a))))))

(defun d05-buttons (d05-input)
  (loop for d05-line = (read-line d05-input nil nil)
        while d05-line
        append (loop with d05-start = 0
                     for d05-left = (position #\[ d05-line :start d05-start)
                     for d05-right = (and d05-left
                                          (position #\] d05-line :start d05-left))
                     while d05-left
                     do (assert d05-right)
                     collect (d05-button (subseq d05-line (1+ d05-left) d05-right))
                     do (setf d05-start (1+ d05-right)))))

(defun d05-bit-indices (d05-mask)
  (loop for d05-pending = d05-mask
          then (logand d05-pending (1- d05-pending))
        while (plusp d05-pending)
        collect (1- (integer-length (logand d05-pending (- d05-pending))))))

(defun d05-reachable (d05-buttons &optional d05-presses d05-limit)
  (let ((d05-seen 1) (d05-frontier 1))
    (loop for d05-depth from 0
          while (and (plusp d05-frontier)
                     (or (null d05-presses) (< d05-depth d05-presses)))
          do (let ((d05-next 0))
               (dolist (d05-n (d05-bit-indices d05-frontier))
                 (dolist (d05-function d05-buttons)
                   (let ((d05-value (funcall d05-function d05-n)))
                     (when (or (null d05-limit) (<= d05-value d05-limit))
                       (setf d05-next (logior d05-next (ash 1 d05-value)))))))
               (setf d05-frontier (logandc2 d05-next d05-seen)
                     d05-seen (logior d05-seen d05-frontier))))
    d05-seen))

(defun d05-mask-sum (d05-mask)
  (reduce #'+ (d05-bit-indices d05-mask) :initial-value 0))
