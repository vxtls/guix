# The FriCAS Shoe translator

Shoe is a programming language that FriCAS uses internally. Its translator
reads Shoe code and writes the equivalent program in Common Lisp. The seven
files below are generated Lisp text in `src/boot/compiled/` in the FriCAS
source tree. Each has a matching `.boot` source file one directory up.
[Upstream translator notes](https://github.com/fricas/fricas/blob/50fcb9c9b8f54e25e7da96bcaa9be09981016541/src/boot/Makenotes.tex#L49)

## `btincl2.clisp` reads files and handles directives

It reads the source a line at a time and keeps line numbers for error
messages. Ordinary lines go on to the next stage. A line beginning with
`)include` inserts another Shoe file at that point. `)includelisp` supplies
Common Lisp, while `)includelines` supplies text to copy into the output.

It also keeps track of nested `)if`, `)elseif`, and `)else` blocks. It
evaluates a condition when that branch can be used and passes through only
the lines from the selected branch. `)endif` closes the block. If the file
ends before it closes, the reader reports an error.

## `typrops.clisp` sets up names and operator properties

This file sets up tables that the other files consult. One table gives each
keyword or punctuation mark an internal name, such as `PLUS` for `+`.
Other tables describe where operators can appear. For example, `not` goes
before a value, while `+` can go between two values.

The tables also tell the translator how to spell some operations in Lisp.
For example, Shoe's `^` becomes Lisp's `EXPT`, which raises a number to
a power. The tables supply starting values for operations that combine many
items, such as zero for addition.

## `btscan2.clisp` breaks each line into tokens

A token is one piece of code, such as a name, a number, or an operator.
The scanner reads characters in order and recognizes names, keywords,
numbers, strings, and punctuation. It keeps each token's kind, value, and
position. In `x + 12`, it returns a name, a plus sign, and the single
number `12`.

The scanner skips ordinary spaces and comments. It handles directives that
the reader has kept, such as `)lisp` and `)line`, as special tokens. It
also turns `)package` into the Lisp form that selects a package, which is
a named group of Lisp symbols.

## `btpile2.clisp` turns indentation into block boundaries

This file looks at the column where each line's first token begins. A line
indented farther can belong to a block under the previous line. Lines at
the same level can be grouped together. A line farther left ends the
current block.

It adds markers for the beginning of a block, the boundary between its
items, and the end of the block. It can also join lines that belong to the
same expression, such as a line ending in a comma followed by the next
item. The parser reads the markers to recover the grouping.

## `typars.clisp` reads the structure of the code

This file is the parser. It applies the rules for expressions, function
definitions, assignments, conditions, loops, and patterns. When a rule can
contain a smaller expression, the parser calls the rules for that
expression. It can save its place and return to it when trying a different
rule.

The rules also decide which operations bind together first. In
`2 + 3 * 4`, they group `3 * 4` before the addition. As a rule matches,
the parser calls functions in `tytree1.clisp` to build or convert that
part of the program. It uses token positions to report syntax errors,
such as a missing closing parenthesis.

## `tytree1.clisp` builds the equivalent Lisp code

This file supplies the rules for expressing Shoe operations in Common Lisp.
An addition such as `x + x` becomes a Lisp expression with the operator
first. An `if` becomes a Lisp `COND`, which checks a condition and runs
the matching branch.

It handles cases where one Shoe expression expands into several Lisp
operations. For example, a pattern can check that a value is a list, test
its contents, and give names to parts of it. The file also builds the Lisp
forms for assignments, loops, and function definitions. It tracks which
variables are local to a function and introduces temporary variables where
the generated code needs them.

## `ptyout.clisp` runs the stages and writes the result

The file entry point, `BOOTTOCLC`, reads the Shoe source, puts it through
the stages above, and writes formatted Lisp. It also copies the matching
Shoe lines into the output as comments. If translation reports an error,
it deletes the incomplete output file.

For example, `twice(x) == x + x` defines a function that adds its argument
to itself. The translator writes this Lisp definition.

```lisp
(DEFUN |twice| (|x|) (PROG () (RETURN (+ |x| |x|))))
```
