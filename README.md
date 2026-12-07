# Advent of Code 2026 in Rather Convoluted Lisp

**Expect working solutions.**

**Don't expect them to be normal.**

This is an experiment in recreational programming, mathematical mischief, and solving perfectly sensible problems in absolutely ridiculous ways.

Why rearrange a sequence when mathematics tells you that you don't have to? Why search a forest when you can turn the entire forest into a really big integer?

Yes, I actually did this, much to the consternation of my imaginary advisors.

The objective is to discover the most bizarre yet elegant ways to arrive at the correct answers. Conventional solutions are perfectly fine, but where's the fun in that?

## The Advent Library

Throughout December, `lib.lisp` will evolve into a rather peculiar collection of reusable functions.

Whenever an algorithm or mathematical trick proves useful in another challenge, even in a completely unrelated scenario or purpose, it becomes a candidate for the library.

Every user-defined function and variable carries a prefix identifying the day it originated. These names are permanent, allowing you to trace the ancestry of the code throughout the challenge. It is possible I'll have to extend this practice as the challenge goes on, since functions may be updated to accommodate each day's requirements.

Earlier implementations are preserved so you can see how the solutions evolve as new discoveries are made.

The library isn't being designed in advance. It's emerging from the challenges themselves. It'll be awesome by Christmas!

## Easter Eggs? WTF?

Some of these techniques might look like elaborate Easter eggs. The ridiculous thing is that they're actually doing the computational work. Just not in the normal sense of the initial challenge.

Turning an entire forest into an integer isn't a decorative programming trick. It's the algorithm. And it works!

Of course, there may also be a few genuine Easter eggs scattered throughout the code. Never mind that it's CHRISTMAS!!!

Keep your eyes open. Not every surprise will be immediately obvious. Some are hidden quite deeply, even though the code itself is terse.

## How to Run the Code

I use CLISP for my recreational Lisp programming:

```sh
clisp main01.lisp
clisp main01b.lisp
```

The `b` versions include both parts of the day's challenge, often revealing opportunities for refactoring, code reuse, or an even more peculiar algorithm. Everything is constantly under revision until the end.

SBCL is my preferred Lisp for serious development, but CLISP is my preferred Lisp for jamming. I find it more forgiving about little things like stream buffering, allowing me to concentrate on the mathematics and algorithms rather than implementation details.

When an experiment graduates into something more substantial, I usually "port" it to SBCL, paying closer attention to portability, input/output behaviour and other formalities.

**CLISP is where I play. SBCL is where I polish.**

### Puzzle Inputs

Advent of Code provides personalized puzzle inputs, so yours will differ from mine. Use your own input files locally rather than the ones in this repository. Those are only included because they prove *my* inputs.

Save your input alongside the corresponding Lisp program, for example `main01.txt` for Day 01 or `main05.txt` for Day 05. The `b` versions use the same input unless a separate file is specifically required.

The answers may differ, but the mathematical mischief remains the same.

## Come Back at Christmas

On Christmas Day, or shortly thereafter, I'll publish a retrospective of the entire experiment, including the mathematical discoveries, absurd algorithmic choices, unexpected connections between challenges, and the evolution of The Advent Library.

There's more going on here than simply solving programming puzzles.

For now, some of the code might confuse the hell out of you. That's part of the entertainment. I'll explain the madness at the end. I can't before then, since it very well might change by then.

Those familiar with Douglas Hofstadter's *Metamagical Themas* might appreciate the spirit in which this project is being undertaken.

Good luck to everyone participating! I'm thoroughly enjoying the different solutions people are coming up with, in the gazillion languages they are doing it in!

Mine takes a rather different route. Guaranteed. ;p

**The answers are serious. The journey is recreational.**
