;; Scala build tools sourced from the scala-guix submodule.

(define-module (vxtls packages scala-build-tools)
  #:declarative? #f
  #:use-module (ice-9 ftw))

(define %scala-source-directory
  (let ((file (or (current-filename)
                  (search-path %load-path "vxtls/packages/scala-build-tools.scm"))))
    (string-append (dirname file) "/scala/scala")))

(define %sbt-entry (string-append %scala-source-directory "/sbt.scm"))
(define %scala-build-entry
  (string-append %scala-source-directory "/scala-build.scm"))

;; A regular channel checkout does not contain the private Git submodule.
(define %scala-build-tools-available?
  (and (file-exists? %sbt-entry) (file-exists? %scala-build-entry)))

(when %scala-build-tools-available?
  (add-to-load-path %scala-source-directory)
  (load %sbt-entry)
  (load %scala-build-entry))

(define-public sbt-0.13.18
  (and %scala-build-tools-available?
       (module-ref (resolve-interface '(sbt)) 'sbt-0.13.18)))

(define-public zinc-0.3.15
  (and %scala-build-tools-available?
       (module-ref (resolve-interface '(scala-build)) 'zinc-0.3.15)))
