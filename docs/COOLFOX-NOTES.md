# CoolFox status and measurement notes

> Update: a resident-MinLOD experiment was rejected after its repeatable warm
> run: translation was zero in the scene and the pipeline queue cleared, but
> both frame time and the texture waiting backlog regressed. The unmodified
> CoolFox base remains the visual baseline.

## Target

CoolFox is the NVIDIA Wave32 development branch maintained for a native
1920x1080 display path. The objective is correct material, geometry, lighting,
and streaming behaviour first; performance comparisons are only meaningful
after the shader cache and pipeline library are warm.

This repository does not claim console-equivalent image quality or a fixed
frame rate. Those require repeatable captures and measured evidence.

## Current promoted work

- Resource readback handling for water-related title memory paths.
- Wave32 water-light tile allocation.
- A stable, persistent shader-cache key for source-equivalent runs.

## Active limits under investigation

- Texture residency and title-memory refreshes can dominate frame time even
  after shader translation is fully warm. This appears as late, incomplete, or
  changing material detail.
- Ray-tracing hit work requires a valid acceleration structure. Leaving those
  passes out avoids a known unstable path, but it also leaves visible lighting
  and reflection defects. It must not be enabled without an isolated measured
  test.
- Water, foam, reflections, and dark-light transitions need per-pass evidence;
  they must not be hidden by quality reductions or skip lists.

## Latest measured direction

The active investigation is resource residency, not a missing offline shader
translation pass. In a recent warm-cache scene, dynamic scene variants and
pipeline state could still appear after entering the world, while the dominant
cost remained title-memory synchronization and texture-refresh work. A change
is not promoted merely because more detail becomes visible: it must also avoid
late/corrupted materials and improve the warmed, repeatable measurements.

## Reproducible comparison protocol

1. Use a clean, committed source tree and one declared hypothesis.
2. Warm all available shaders for that exact cache key.
3. Seed and warm the pipeline library, then repeat the same scene after newly
   discovered dynamic variants have been persisted.
4. Compare median frame time, copy-back time, GPU time, texture residency
   backlog, and dropped-draw reasons alongside the visual result.
5. Record the conclusion in Markdown: confirmed, refuted, or inconclusive.

## What not to publish

Never publish title dumps, extracted assets, shader archives, shader bytecode,
captured frames, executable builds, caches, raw logs, or paths to local game
files. Share only source changes, tests, and derived measurements.

