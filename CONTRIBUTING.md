# Contributing

This repository contains source code and development notes for the CoolFox
variant of VIctory. It deliberately contains no game files, shader archives,
captured frames, executable builds, caches, or raw runtime logs.

## Before opening a pull request

- Keep one subsystem and one testable hypothesis per pull request.
- Rebase onto the current `main` branch and do not mix performance work with
  formatting-only changes.
- Add a focused regression test whenever the change has a locally testable
  behaviour.
- Run the relevant unit tests and `cargo check` for every crate changed.
- Warm the shader cache and pipeline library before comparing in-game timing.
  A cold cache is valid for diagnosing cache behaviour, but it is not an FPS
  comparison.
- Report the hardware, driver, scene, build commit, median frame time, pipeline
  queue state, and image observations in the pull request description.

## Evidence expected in a pull request

Use a short Markdown table with before/after measurements. Include only
derived measurements and text summaries. Do not attach or commit title dumps,
shader archives, proprietary assets, raw memory, captured frames, caches, or
compiled binaries.

An image improvement needs an observable reason in the trace, such as fewer
dropped draws, fewer invalid resource accesses, or a corrected resource state.
Do not add skip lists, resolution reductions, mip clamps, or disabled effects
to make an FPS number look better without calling out the image trade-off.

## Review policy

Maintainers review each change before merge. Large fork imports should arrive
as a sequence of small, attributable commits with an explanation of their
dependencies; a fork's claim of performance is not enough evidence to merge it.

