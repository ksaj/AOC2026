# Advent of Code 2026 in Convoluted Lisp

**Expect working solutions.**

**Don't expect them to be normal.**

This is an experiment in recreational programming, mathematical mischief, and solving perfectly sensible problems in seemingly ridiculous ways.

Why rearrange a sequence when mathematics tells you that you don't have to? Why search a forest when you can turn the entire forest into an integer?

Yes, that actually happened.

The objective is to discover the most bizarre yet elegant ways to arrive at the correct answers. Conventional solutions are perfectly fine, but where's the entertainment in that?

## The Advent Library

Throughout December, `lib.lisp` will evolve into a rather peculiar collection of reusable functions.

Whenever an algorithm or mathematical trick proves useful in another challenge, even in a completely unrelated scenario, it becomes a candidate for the library.

Every user-defined function and variable carries a prefix identifying the day it originated. These names are permanent, allowing you to trace the ancestry of the code throughout the challenge.

Earlier implementations are preserved so you can see how the solutions evolve as new discoveries are made.

The library isn't being designed in advance. It's emerging from the challenges themselves.

## Running the Code

I use CLISP for my recreational Lisp programming:

```sh
clisp main01.lisp
clisp main01b.lisp
```

The `b` versions include both parts of the day's challenge, often revealing opportunities for refactoring, code reuse, or an even more peculiar algorithm.

SBCL is awesome, but I tend to reserve it for my more polished and considerably less mischievous projects.

## Come Back at Christmas

On Christmas Day, or shortly thereafter, I'll publish a retrospective of the entire experiment, including the mathematical discoveries, absurd algorithmic choices, unexpected connections between challenges, and the evolution of The Advent Library.

There's more going on here than simply solving programming puzzles.

For now, some of the code might confuse the hell out of you. That's part of the entertainment. I'll explain the madness at the end.

Those familiar with Douglas Hofstadter's *Metamagical Themas* might appreciate the spirit in which this project is being undertaken.

Good luck to everyone participating! I'm thoroughly enjoying the different solutions people are coming up with.

Mine might take a rather different route. ;p

**The answers are serious. The journey is recreational.**
