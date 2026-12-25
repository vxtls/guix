;;; GNU Guix package definition for FriCAS.

(define-module (vxtls packages fricas)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix packages)
  #:use-module (guix build-system gnu)
  #:use-module (guix licenses)
  #:use-module (gnu packages autotools)
  #:use-module (gnu packages base)
  #:use-module (gnu packages lisp)
  #:use-module (gnu packages multiprecision)
  #:use-module (gnu packages xorg))

(define-public fricas
  (let ((commit "50fcb9c9b8f54e25e7da96bcaa9be09981016541")
        (revision "0"))
    (package
      (name "fricas")
      (version (git-version "2025.12.23" revision commit))
      ;; The Git checkout still supplies the pre-generated Shoe translator
      ;; sources in src/boot/compiled for the initial bootstrap stage.
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://github.com/fricas/fricas.git")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32
           "0h1h7fq5s2jcwh990kryvp8aiyn6r5y27521vz3rqqk8pl1q9xpr"))))
      (build-system gnu-build-system)
      (native-inputs
       (list autoconf
             font-alias
             font-misc-misc
             which
             xvfb-run))
      (inputs
       (list gmp
             libice
             libsm
             libx11
             libxau
             libxdmcp
             libxpm
             libxt
             sbcl))
      (arguments
       (list
        #:out-of-source? #t
        ;; FRICASsys includes an SBCL image that must survive installation.
        #:strip-binaries? #f
        #:configure-flags
        #~(list "--with-lisp=sbcl"
                "--enable-gmp")
        ;; Use the X11 bitmap fonts requested by the viewport programs when
        ;; rendering the HyperDoc examples under Xvfb.
        #:make-flags
        #~(list (string-append
                 "XVFB=xvfb-run -a -s '-screen 0 1024x768x24 -fp "
                 #$(file-append font-misc-misc "/share/fonts/X11/misc")
                 "," #$(file-append font-alias "/share/fonts/X11/misc")
                 ",built-ins'"))
        #:phases
        #~(modify-phases %standard-phases
            (add-after 'unpack 'regenerate-configure
              (lambda _
                (invoke "sh" "build-setup.sh")))
            (add-after 'unpack 'patch-sman-shell
              (lambda _
                ;; sman uses a shell to launch FriCAS and HyperDoc, including
                ;; when it generates the help pages in the Guix sandbox.
                (substitute* "src/sman/sman.c"
                  (("/bin/sh") (which "sh"))))))))
      (home-page "https://fricas.org/")
      (synopsis "General-purpose computer algebra system")
      (description
       "FriCAS is a general-purpose computer algebra system.  It provides
symbolic and numerical mathematics through a strongly typed algebra language,
an interactive interpreter, and a compiler for its Boot and Spad languages.")
      (license bsd-3))))
