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

;; *--o--*--o--*--o--*

(defun d06-read-wires (d06-input)
  (let ((d06-wires (make-hash-table))
        (*read-eval* nil))
    (loop for d06-line = (read-line d06-input nil nil)
          while d06-line
          do (with-input-from-string
                 (d06-stream (substitute #\Space #\,
                               (substitute #\Space #\- d06-line)))
               (let ((d06-a (read d06-stream nil nil)))
                 (when d06-a
                   (setf (gethash d06-a d06-wires)
                         (gethash d06-a d06-wires 0))
                   (loop for d06-b = (read d06-stream nil nil)
                         while d06-b
                         do (setf (gethash d06-a d06-wires)
                                  (logior (gethash d06-a d06-wires 0)
                                          (ash 1 d06-b))
                                  (gethash d06-b d06-wires)
                                  (logior (gethash d06-b d06-wires 0)
                                          (ash 1 d06-a))))))))
    d06-wires))

(defun d06-centre (d06-wires)
  (let ((d06-survivors 0))
    (maphash (lambda (d06-id d06-neighbours)
               (declare (ignore d06-neighbours))
               (setf d06-survivors (logior d06-survivors (ash 1 d06-id))))
             d06-wires)
    (loop while (> (logcount d06-survivors) 1)
          do (let ((d06-inner
                     (loop for d06-id in (d05-bit-indices d06-survivors)
                           when (= 4 (logcount
                                      (logand d06-survivors
                                              (gethash d06-id d06-wires))))
                             sum (ash 1 d06-id))))
               (assert (and (plusp d06-inner) (/= d06-inner d06-survivors)))
               (setf d06-survivors d06-inner)))
    (assert (= 1 (logcount d06-survivors)))
    (first (d05-bit-indices d06-survivors))))

;; *--o--*--o--*--o--*

(defun d07-words (d07-line)
  (loop with d07-start = 0
        for d07-end = (position #\Space d07-line :start d07-start)
        collect (subseq d07-line d07-start d07-end)
        while d07-end
        do (setf d07-start (1+ d07-end))))

(defun d07-complex (d07-pair)
  (let ((d07-comma (position #\, d07-pair)))
    (complex (parse-integer d07-pair :end d07-comma)
             (parse-integer d07-pair :start (1+ d07-comma)))))

(defun d07-read-locations (d07-input)
  (let ((d07-rules (make-hash-table :test #'equal)))
    (loop for d07-line = (read-line d07-input nil nil)
          while d07-line
          unless (zerop (length d07-line))
            do (destructuring-bind (d07-name d07-is &rest d07-parts)
                   (d07-words d07-line)
                 (assert (string= d07-is "is"))
                 (push (cond ((string= (first d07-parts) "at")
                              (list :at (d07-complex (second d07-parts))))
                             ((string= (first d07-parts) "between")
                              (list :between (second d07-parts)
                                    (fourth d07-parts)))
                             (t (list :from (d07-complex (first d07-parts))
                                      (third d07-parts))))
                       (gethash d07-name d07-rules))))
    d07-rules))

;; Why calculate a location when all you need is its weight?
(defun d07-affine (d07-rules d07-target)
  (let ((d07-weights (make-hash-table :test #'equal))
        (d07-offset 0))
    (labels ((d07-walk (d07-name d07-weight d07-path)
               (assert (not (member d07-name d07-path :test #'equal)))
               (let ((d07-definitions (gethash d07-name d07-rules)))
                 (assert (= 1 (length d07-definitions)) ()
                         "Expected one definition for ~a" d07-name)
                 (destructuring-bind (d07-kind d07-a &optional d07-b)
                     (first d07-definitions)
                   (ecase d07-kind
                     (:at (incf (gethash d07-name d07-weights 0)
                                d07-weight))
                     (:from (incf d07-offset (* d07-weight d07-a))
                            (d07-walk d07-b d07-weight
                                      (cons d07-name d07-path)))
                     (:between (d07-walk d07-a (/ d07-weight 2)
                                         (cons d07-name d07-path))
                               (d07-walk d07-b (/ d07-weight 2)
                                         (cons d07-name d07-path))))))))
      (d07-walk d07-target 1 nil))
    (values d07-weights d07-offset)))

(defun d07-locate (d07-rules &optional (d07-target "SHOVEL"))
  (multiple-value-bind (d07-weights d07-offset)
      (d07-affine d07-rules d07-target)
    (+ d07-offset
       (loop for d07-name being the hash-keys of d07-weights
             using (hash-value d07-weight)
             sum (* d07-weight
                    (second (first (gethash d07-name d07-rules))))))))


;; *--o--*--o--*--o--*

;; Recover a character from its ancestry, not from an expanded string.
;; I eventually reread the instructions, largely out of curiosity.
(defun d08-character (d08-seed d08-position)
  (loop with d08-size = (length d08-seed)
        while (> d08-position d08-size)
        do (let* ((d08-q (- d08-position d08-size))
                  (d08-n (floor (1+ (isqrt (- (* 8 d08-q) 7))) 2)))
             (setf d08-position
                   (- (+ (* 2 d08-n)
                         (/ (* d08-n (1- d08-n)) 2))
                      d08-q)))
        finally
           (return (char d08-seed (1- d08-position)))))

(defun d08-password (d08-seed d08-start d08-length)
  (coerce (loop for d08-position from d08-start below (+ d08-start d08-length)
                collect (d08-character d08-seed d08-position))
          'string))

(defun d08-read-parameters (d08-input)
  (values (string-trim '(#\Space #\Tab #\Return)
                       (subseq (read-line d08-input) 5))
          (parse-integer (subseq (read-line d08-input) 15))
          (parse-integer (subseq (read-line d08-input) 16))))

;; *--o--*--o--*--o--*

;; Direction bits: north, east, south, west. Column stride matches print cost.
(defparameter d09-shapes #(5 10 6 12 3 9))
(defparameter d09-deltas #(-1 1000 1 -1000))
(defparameter d09-costs #(2 3 5 7 11 13))

(defun d09-read-board (d09-input)
  (let ((d09-rows (loop for d09-line = (read-line d09-input nil nil)
                        while d09-line collect d09-line)))
    (assert (and d09-rows (< (length d09-rows) 1000)
                 (plusp (length (first d09-rows)))
                 (every (lambda (d09-row)
                          (and (= (length d09-row) (length (first d09-rows)))
                               (every (lambda (d09-cell)
                                        (find d09-cell "#.|-F7LJ"))
                                      d09-row)))
                        d09-rows)))
    ;; The forest function has been turned ninety degrees.
    (let* ((d09-columns
             (loop for d09-x below (length (first d09-rows))
                   collect (map 'string (lambda (d09-row) (char d09-row d09-x))
                                d09-rows)))
           (d09-masks
             (map 'vector
                  (lambda (d09-character)
                    (loop for d09-column in d09-columns
                          for d09-x from 0
                          sum (ash (d03-row-mask d09-column d09-character)
                                   (* 1000 d09-x))))
                  "|-F7LJ."))
           (d09-damaged (aref d09-masks 6)))
      (map 'vector (lambda (d09-mask) (logior d09-mask d09-damaged))
           (subseq d09-masks 0 6)))))

(defun d09-neighbours (d09-domains d09-board d09-direction)
  (let ((d09-yes 0) (d09-no 0)
        (d09-opposite (mod (+ d09-direction 2) 4))
        (d09-shift (- (aref d09-deltas d09-direction))))
    (loop for d09-shape across d09-shapes
          for d09-mask across d09-domains
          do (if (logbitp d09-opposite d09-shape)
                 (setf d09-yes (logior d09-yes d09-mask))
                 (setf d09-no (logior d09-no d09-mask))))
    ;; An obstruction or missing neighbour permits only no connection.
    (values (logand d09-board (ash d09-yes d09-shift))
            (logand d09-board
                    (logior (ash d09-no d09-shift)
                            (lognot (ash d09-board d09-shift)))))))

(defun d09-repair (d09-domains)
  (let ((d09-board (reduce #'logior d09-domains :initial-value 0)))
    (loop
      (let ((d09-yes (make-array 4)) (d09-no (make-array 4)))
        (dotimes (d09-direction 4)
          (multiple-value-bind (d09-connected d09-disconnected)
              (d09-neighbours d09-domains d09-board d09-direction)
            (setf (aref d09-yes d09-direction) d09-connected
                  (aref d09-no d09-direction) d09-disconnected)))
        (let ((d09-next
                (map 'vector
                     (lambda (d09-shape d09-mask)
                       (dotimes (d09-direction 4 d09-mask)
                         (setf d09-mask
                               (logand d09-mask
                                       (aref (if (logbitp d09-direction d09-shape)
                                                 d09-yes d09-no)
                                             d09-direction)))))
                     d09-shapes d09-domains)))
          (assert (= d09-board (reduce #'logior d09-next :initial-value 0)))
          (when (equalp d09-next d09-domains)
            (return d09-next))
          (setf d09-domains d09-next))))))

(defun d09-print-time (d09-domains)
  (let ((d09-seen 0) (d09-multiple 0))
    (loop for d09-mask across d09-domains
          do (setf d09-multiple (logior d09-multiple (logand d09-seen d09-mask))
                   d09-seen (logior d09-seen d09-mask)))
    ;; Day 05's microwave is now involved in PCB printing.
    (loop for d09-mask across d09-domains
          for d09-cost across d09-costs
          for d09-unique = (logandc2 d09-mask d09-multiple)
          sum (* d09-cost (+ (d05-mask-sum d09-unique)
                             (logcount d09-unique))))))


;; *--o--*--o--*--o--*

(defun d10-read-regions (d10-input)
  (let ((d10-regions nil) (d10-rows nil))
    (loop for d10-line = (read-line d10-input nil nil)
          while d10-line
          do (if (zerop (length d10-line))
                 (when d10-rows
                   (push (nreverse d10-rows) d10-regions)
                   (setf d10-rows nil))
                 (push d10-line d10-rows)))
    (when d10-rows (push (nreverse d10-rows) d10-regions))
    (nreverse d10-regions)))

(defun d10-region-mask (d10-rows d10-character d10-stride)
  (loop for d10-row in d10-rows for d10-y from 0
        sum (ash (d03-row-mask d10-row d10-character)
                 (* d10-y d10-stride))))

;; Tree components, exactly one robot and one shelter apiece.
;; The route is what remains after the labyrinth is demolished.
(defun d10-minimum-moves (d10-rows)
  (let* ((d10-width (length (first d10-rows)))
         (d10-stride (1+ d10-width))
         (d10-robots (d10-region-mask d10-rows #\@ d10-stride))
         (d10-shelters (d10-region-mask d10-rows #\S d10-stride))
         (d10-ends (logior d10-robots d10-shelters))
         (d10-survivors (logior d10-ends
                         (d10-region-mask d10-rows #\. d10-stride))))
    (assert (every (lambda (d10-row) (= (length d10-row) d10-width)) d10-rows))
    (assert (= (logcount d10-robots) (logcount d10-shelters)))
    (loop
      (let* ((d10-a (ash d10-survivors 1))
             (d10-b (ash d10-survivors -1))
             (d10-c (ash d10-survivors d10-stride))
             (d10-d (ash d10-survivors (- d10-stride)))
             (d10-inner (logior (logand d10-a d10-b)
                                (logand d10-c d10-d)
                                (logand (logior d10-a d10-b)
                                        (logior d10-c d10-d))))
             (d10-next (logand d10-survivors (logior d10-ends d10-inner))))
        (when (= d10-next d10-survivors)
          (return (- (logcount d10-next) (logcount d10-robots))))
        (setf d10-survivors d10-next)))))
;; *--o--*--o--*--o--*

;; An instruction is (sign offset guard threshold).
;; Its active branch is sign*x + offset; its inactive branch is x.
(defun d11-read-program (d11-input)
  (loop for d11-line = (read-line d11-input nil nil)
        while d11-line
        unless (zerop (length d11-line))
          collect
          (let* ((d11-tokens (d07-words d11-line))
                 (d11-addition (string= (third d11-tokens) "acc"))
                 (d11-guard (eighth d11-tokens)))
            (assert (member (length d11-tokens) '(5 9)))
            (list (if d11-addition 1 -1)
                  (parse-integer (if d11-addition
                                     (fifth d11-tokens)
                                     (third d11-tokens)))
                  (cond ((null d11-guard) nil)
                        ((string= d11-guard "<") :lt)
                        ((string= d11-guard ">") :gt)
                        (t (error "Invalid accumulator comparison.")))
                  (if d11-guard (parse-integer (ninth d11-tokens)) 0)))))

;; Reduce one execution path to an affine function, with an inclusive
;; integer interval on which all its branch choices remain unchanged.
;; NIL bounds mean unbounded. Values: result, sign, offset, low, high.
(defun d11-affine-path (d11-program d11-start)
  (let ((d11-a 1) (d11-b 0) (d11-low nil) (d11-high nil))
    (dolist (d11-instruction d11-program)
      (destructuring-bind (d11-sign d11-offset d11-guard d11-threshold)
          d11-instruction
        (let* ((d11-value (+ (* d11-a d11-start) d11-b))
               (d11-take (case d11-guard
                           (:lt (< d11-value d11-threshold))
                           (:gt (> d11-value d11-threshold))
                           (otherwise t))))
          (when d11-guard
            (let* ((d11-lower (if (eq d11-guard :gt) d11-take (not d11-take)))
                   (d11-edge (+ d11-threshold
                               (cond ((not d11-take) 0)
                                     ((eq d11-guard :lt) -1)
                                     (t 1))))
                   (d11-bound (* d11-a (- d11-edge d11-b))))
              (if (eq d11-lower (= d11-a 1))
                  (setf d11-low (if d11-low (max d11-low d11-bound) d11-bound))
                  (setf d11-high (if d11-high (min d11-high d11-bound) d11-bound)))))
          (when d11-take
            (setf d11-a (* d11-sign d11-a)
                  d11-b (+ (* d11-sign d11-b) d11-offset))))))
    (values (+ (* d11-a d11-start) d11-b)
            d11-a d11-b d11-low d11-high)))

;; An interval (low high weight) represents WEIGHT original inputs at
;; every integer in the inclusive interval. Split, reflect or translate,
;; then superimpose the populations by summing their boundary events.
(defun d11-density-step (d11-intervals d11-instruction)
  (destructuring-bind (d11-sign d11-offset d11-guard d11-threshold)
      d11-instruction
    (let ((d11-events (make-hash-table)))
      (labels ((d11-add (d11-lo d11-hi d11-weight)
                 (when (<= d11-lo d11-hi)
                   (incf (gethash d11-lo d11-events 0) d11-weight)
                   (decf (gethash (1+ d11-hi) d11-events 0) d11-weight)))
               (d11-move (d11-lo d11-hi d11-weight)
                 (when (<= d11-lo d11-hi)
                   (if (= d11-sign 1)
                       (d11-add (+ d11-lo d11-offset)
                                (+ d11-hi d11-offset) d11-weight)
                       (d11-add (- d11-offset d11-hi)
                                (- d11-offset d11-lo) d11-weight)))))
        (dolist (d11-interval d11-intervals)
          (destructuring-bind (d11-lo d11-hi d11-weight) d11-interval
            (case d11-guard
              (:lt
               (d11-add (max d11-lo d11-threshold) d11-hi d11-weight)
               (d11-move d11-lo (min d11-hi (1- d11-threshold)) d11-weight))
              (:gt
               (d11-add d11-lo (min d11-hi d11-threshold) d11-weight)
               (d11-move (max d11-lo (1+ d11-threshold)) d11-hi d11-weight))
              (otherwise (d11-move d11-lo d11-hi d11-weight)))))
        (let ((d11-weight 0) (d11-last nil) (d11-result nil))
          (dolist (d11-key (sort (loop for d11-key being the hash-keys of d11-events
                                      using (hash-value d11-change)
                                      unless (zerop d11-change) collect d11-key)
                                #'<))
            (when (plusp d11-weight)
              (push (list d11-last (1- d11-key) d11-weight) d11-result))
            (incf d11-weight (gethash d11-key d11-events))
            (assert (not (minusp d11-weight)))
            (setf d11-last d11-key))
          (assert (zerop d11-weight))
          (nreverse d11-result))))))

;; Each inverse instruction increases |x| by at most |offset|, so the
;; finite starting interval contains every possible preimage of TARGET.
;; No individual location IDs need be generated.
(defun d11-count-preimages (d11-program d11-target)
  (let* ((d11-bound (+ (abs d11-target)
                       (loop for d11-instruction in d11-program
                             sum (abs (second d11-instruction)))))
         (d11-density (list (list (- d11-bound) d11-bound 1))))
    (dolist (d11-instruction d11-program)
      (setf d11-density (d11-density-step d11-density d11-instruction)))
    (loop for (d11-lo d11-hi d11-weight) in d11-density
          when (<= d11-lo d11-target d11-hi) return d11-weight
          finally (return 0))))

;; *--o--*--o--*--o--*
;; The workshop has been excused from attending its own solution.

(defun d12-read-rooms (d12-input)
  (let ((d12-rooms (make-hash-table)))
    (labels ((d12-next ()
               (loop for d12-line = (read-line d12-input nil nil)
                     while d12-line
                     unless (zerop (length (string-trim '(#\Space #\Tab #\Return) d12-line)))
                       return (string-trim '(#\Space #\Tab #\Return) d12-line))))
      (loop for d12-header = (d12-next) while d12-header
            do (assert (and (>= (length d12-header) 9)
                            (string= d12-header "Room \"" :end1 6)))
               (let* ((d12-name (char d12-header 6))
                      (d12-first (d12-next))
                      (d12-n (length d12-first))
                      (d12-template (make-array d12-n))
                      (d12-mundane (make-array d12-n)))
                 (assert (oddp d12-n))
                 (setf (aref d12-template 0) d12-first)
                 (loop for d12-i from 1 below d12-n
                       do (setf (aref d12-template d12-i) (d12-next)))
                 (dotimes (d12-i d12-n)
                   (setf (aref d12-mundane d12-i) (d12-next)))
                 (assert (and (every (lambda (d12-row) (= (length d12-row) d12-n)) d12-template)
                              (every (lambda (d12-row) (= (length d12-row) d12-n)) d12-mundane)))
                 (setf (gethash d12-name d12-rooms)
                       (cons d12-template d12-mundane)))))
    d12-rooms))

;; Four central doors, clockwise N E S W. NIL means disconnected.
;; A padded integer floor mask prevents horizontal wraparound.
(defun d12-door-costs (d12-grid)
  (let* ((d12-n (length d12-grid)) (d12-stride (1+ d12-n))
         (d12-mid (floor d12-n 2))
         (d12-doors (vector d12-mid
                            (+ (* d12-mid d12-stride) (1- d12-n))
                            (+ (* (1- d12-n) d12-stride) d12-mid)
                            (* d12-mid d12-stride)))
         (d12-floor (loop for d12-row across d12-grid for d12-y from 0
                          sum (ash (d03-row-mask d12-row #\.) (* d12-y d12-stride))))
         (d12-costs (make-array '(4 4) :initial-element nil)))
    (dotimes (d12-a 4)
      (let ((d12-start (ash 1 (aref d12-doors d12-a))))
        (assert (plusp (logand d12-floor d12-start)))
        (loop with d12-seen = 0
              for d12-front = d12-start then
                (logand d12-floor (lognot d12-seen)
                        (logior (ash d12-front 1) (ash d12-front -1)
                                (ash d12-front d12-stride) (ash d12-front (- d12-stride))))
              for d12-distance from 0
              while (plusp d12-front)
              do (setf d12-seen (logior d12-seen d12-front))
                 (dotimes (d12-b 4)
                   (when (and (/= d12-a d12-b)
                              (logbitp (aref d12-doors d12-b) d12-front))
                     (setf (aref d12-costs d12-a d12-b) d12-distance))))))
    ;; The arithmetic shortcut requires at most one nontrivial door component.
    (dotimes (d12-a 4)
      (dotimes (d12-b 4)
        (when (and (/= d12-a d12-b)
                   (some (lambda (d12-i) (aref d12-costs d12-a d12-i)) '(0 1 2 3))
                   (some (lambda (d12-i) (aref d12-costs d12-b d12-i)) '(0 1 2 3)))
          (assert (aref d12-costs d12-a d12-b)))))
    d12-costs))

;; Contract each child's nontrivial doorway component to a hub.
;; This hub is topological only, not a claim about additive star distances.
;; Compile each unique route into (crossings . ((room entry exit) ...)).
(defun d12-room-recurrences (d12-template d12-costs d12-own)
  (let* ((d12-n (length d12-template)) (d12-mid (floor d12-n 2))
         (d12-size (* 5 d12-n d12-n))
         (d12-graph (make-array d12-size :initial-element nil))
         (d12-labels (make-array d12-size :initial-element nil))
         (d12-outer nil) (d12-central (make-array 4))
         (d12-result (make-array '(4 4) :initial-element nil)))
    (labels ((d12-node (d12-y d12-x d12-door)
               (+ (* 5 (+ (* d12-y d12-n) d12-x)) d12-door))
             (d12-name-at (d12-y d12-x) (char (aref d12-template d12-y) d12-x))
             (d12-active (d12-y d12-x d12-door)
               (let ((d12-c (gethash (d12-name-at d12-y d12-x) d12-costs)))
                 (assert d12-c)
                 (some (lambda (d12-i) (aref d12-c d12-door d12-i)) '(0 1 2 3))))
             (d12-edge (d12-u d12-v)
               (push d12-v (aref d12-graph d12-u))
               (push d12-u (aref d12-graph d12-v))))
      (dotimes (d12-y d12-n)
        (dotimes (d12-x d12-n)
          (dotimes (d12-door 4)
            (when (d12-active d12-y d12-x d12-door)
              (d12-edge (d12-node d12-y d12-x d12-door) (d12-node d12-y d12-x 4))
              (when (case d12-door (0 (zerop d12-y)) (1 (= d12-x (1- d12-n)))
                          (2 (= d12-y (1- d12-n))) (3 (zerop d12-x)))
                (push (d12-node d12-y d12-x d12-door) d12-outer))))
          (when (and (< d12-x (1- d12-n)) (d12-active d12-y d12-x 1)
                     (d12-active d12-y (1+ d12-x) 3))
            (d12-edge (d12-node d12-y d12-x 1) (d12-node d12-y (1+ d12-x) 3)))
          (when (and (< d12-y (1- d12-n)) (d12-active d12-y d12-x 2)
                     (d12-active (1+ d12-y) d12-x 0))
            (d12-edge (d12-node d12-y d12-x 2) (d12-node (1+ d12-y) d12-x 0)))))
      (setf (aref d12-central 0) (d12-node 0 d12-mid 0)
            (aref d12-central 1) (d12-node d12-mid (1- d12-n) 1)
            (aref d12-central 2) (d12-node (1- d12-n) d12-mid 2)
            (aref d12-central 3) (d12-node d12-mid 0 3))
      ;; Verify every component is a tree and record its boundary signature.
      (dotimes (d12-root d12-size)
        (when (and (aref d12-graph d12-root) (null (aref d12-labels d12-root)))
          (let ((d12-stack (list d12-root)) (d12-vcount 0) (d12-ecount 0))
            (setf (aref d12-labels d12-root) d12-root)
            (loop for d12-u = (pop d12-stack) while d12-u
                  do (incf d12-vcount)
                     (incf d12-ecount (length (aref d12-graph d12-u)))
                     (dolist (d12-v (aref d12-graph d12-u))
                       (unless (aref d12-labels d12-v)
                         (setf (aref d12-labels d12-v) d12-root)
                         (push d12-v d12-stack))))
            (assert (= d12-ecount (* 2 (1- d12-vcount)))))))
      (dolist (d12-u d12-outer)
        (when (some (lambda (d12-v) (and (/= d12-u d12-v)
                                       (eql (aref d12-labels d12-u) (aref d12-labels d12-v))))
                    d12-outer)
          (assert (find d12-u d12-central))))
      (dotimes (d12-a 4)
        (let* ((d12-start (aref d12-central d12-a))
               (d12-parent (make-array d12-size :initial-element nil))
               (d12-stack (list d12-start)))
          (setf (aref d12-parent d12-start) d12-start)
          (loop for d12-u = (pop d12-stack) while d12-u
                do (dolist (d12-v (aref d12-graph d12-u))
                     (unless (aref d12-parent d12-v)
                       (setf (aref d12-parent d12-v) d12-u)
                       (push d12-v d12-stack))))
          (dotimes (d12-b 4)
            (unless (= d12-a d12-b)
              (let ((d12-end (aref d12-central d12-b)))
                (assert (eq (not (null (aref d12-parent d12-end)))
                            (not (null (aref d12-own d12-a d12-b)))))
                (when (aref d12-parent d12-end)
                  (let ((d12-u d12-end) (d12-crossings 0) (d12-terms nil))
                    (loop for d12-v = (aref d12-parent d12-u)
                          until (= d12-u d12-start)
                          do (if (= (mod d12-v 5) 4)
                                 (let* ((d12-w (aref d12-parent d12-v))
                                        (d12-cell (floor d12-u 5))
                                        (d12-name (d12-name-at (floor d12-cell d12-n) (mod d12-cell d12-n))))
                                   (push (list d12-name (mod d12-w 5) (mod d12-u 5)) d12-terms)
                                   (setf d12-u d12-w))
                                 (progn (incf d12-crossings) (setf d12-u d12-v))))
                    (setf (aref d12-result d12-a d12-b) (cons d12-crossings d12-terms))))))))))
    d12-result))

(defun d12-workshop-distance (d12-rooms &optional (d12-expansions 8) (d12-root #\T))
  (let ((d12-costs (make-hash-table)) (d12-rules (make-hash-table)))
    (maphash (lambda (d12-name d12-room)
               (setf (gethash d12-name d12-costs) (d12-door-costs (cdr d12-room)))) d12-rooms)
    (maphash (lambda (d12-name d12-room)
               (setf (gethash d12-name d12-rules)
                     (d12-room-recurrences (car d12-room) d12-costs (gethash d12-name d12-costs)))) d12-rooms)
    (dotimes (d12-level (1+ d12-expansions))
      (let ((d12-next (make-hash-table)))
        (maphash
         (lambda (d12-name d12-rule)
           (let ((d12-table (make-array '(4 4) :initial-element nil)))
             (dotimes (d12-a 4)
               (dotimes (d12-b 4)
                 (let ((d12-expr (aref d12-rule d12-a d12-b)))
                   (when d12-expr
                     (setf (aref d12-table d12-a d12-b)
                           (+ (car d12-expr)
                              (loop for (d12-child d12-entry d12-exit) in (cdr d12-expr)
                                    sum (aref (gethash d12-child d12-costs) d12-entry d12-exit))))))))
             (setf (gethash d12-name d12-next) d12-table))) d12-rules)
        (setf d12-costs d12-next)))
    (or (aref (gethash d12-root d12-costs) 3 1) (error "No west-to-east route."))))
