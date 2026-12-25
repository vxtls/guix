(define-module (vxtls packages sagemath)
  #:use-module (guix build-system meson)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module (gnu packages algebra)
  #:use-module (gnu packages check)
  #:use-module (gnu packages multiprecision)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages python)
  #:use-module (gnu packages python-xyz)
  #:use-module ((gnu packages sagemath) #:prefix upstream:)
  #:use-module (vxtls packages fricas))

(define-public sagemath-giac
  (package
    (name "sagemath-giac")
    (version "0.1.4")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/sagemath/sagemath-giac.git")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32 "0y4ls2as1gpvpwzmwackc87bv14p0r5v0i71ks00vgzsxllbmxcd"))))
    (build-system meson-build-system)
    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          (replace 'check
            (lambda* (#:key tests? #:allow-other-keys)
              (when tests?
                ;; Sage and its embedded Maxima need writable user directories
                ;; when doctests create symbolic assumptions or simplify terms.
                (setenv "DOT_SAGE" (string-append (getcwd) "/.sage"))
                (setenv "MAXIMA_USERDIR" (string-append (getcwd) "/.maxima"))
                ;; The namespace package spans the source and build trees.
                (setenv "PYTHONPATH"
                        (string-append (canonicalize-path "../source/src")
                                       ":" (getcwd) "/src"))
                ;; Sage's launcher exposes its Python runtime dependencies.
                (with-directory-excursion "../source"
                  (invoke "sage" "-c"
                          "import pytest\nraise SystemExit(pytest.main([]))"))))))))
    (native-inputs (list pkg-config python-wrapper python-cython python-pytest))
    (inputs (list giac gmp mpc mpfr upstream:sage))
    (propagated-inputs (list python-cysignals upstream:python-gmpy2))
    (home-page "https://github.com/sagemath/sagemath-giac")
    (synopsis "Giac library interface for SageMath")
    (description
     "This Cython extension lets SageMath call the Giac computer algebra
library and convert results to SageMath objects.  It provides a backend for
symbolic integration and Gröbner basis computations.")
    (license license:gpl3+)))

(define-public sage
  (package/inherit upstream:sage
    ;; Prefer this revision when Guix also offers the same upstream release.
    (version (string-append (package-version upstream:sage) "-vxtls1"))
    (inputs
     (modify-inputs (package-inputs upstream:sage)
       (append fricas giac sagemath-giac)))
    (arguments
     (substitute-keyword-arguments (package-arguments upstream:sage)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-after 'wrap 'wrap-cas-commands
              (lambda _
                ;; The Python wrapper already includes the Giac extension.
                ;; The command-line interfaces discover both tools on PATH.
                (wrap-program (string-append #$output "/bin/sage")
                  `("PATH" prefix
                    (,#$(file-append (this-package-input "fricas") "/bin")
                     ,#$(file-append (this-package-input "giac") "/bin"))))))))))
    (description
     (string-append (package-description upstream:sage)
                    "  This build includes the Giac and FriCAS backends."))))
