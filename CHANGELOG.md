# Changelog

All notable changes to Bushy Business are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html). Dates use DD/MM/YYYY.

## [Unreleased]

## [1.1.0] - 02/01/2027

### Added

- Support for PorcPubes v3.0 plugin variants: `porcPubes.esp` (CBBE) and `porcPubes.esl` (CBBE ESL and Fusion Girl). All three variants share the same overlay templates (#2).

## [1.0.1] - 01/01/2027

### Fixed

- Automatic growth no longer stops when the selected source plugin is missing; the growth timer keeps running so enabling or installing the pack later resumes growth on the next tick (#4, PR #7).

## [1.0.0] - 31/12/2026

### Added

- Configurable, deterministic pubic-hair growth for the female player character with PorcPubes (Blonde, Brunette, Ginger; 19 styles each in an in-game-tuned order) and Pubes Forever (15 styles).
- MCM Growth page: enable toggle, source selector, hours per growth (style), Grow Now, Quick Start and Reset Growth.
- OneTrimmer by Red Star Ltd.: craftable MISC item, drop-to-use prompt, trim options (tidy / randomized Bit and Lot / clean shave), fusion cell and cooking-oil costs, shaving delay, random lines and per-choice sound clips.
- Optional radiation shedding MCM page with configurable threshold and severity-scaled drops.
- Debug page: notifications toggle, previous/next style, Show Current Status, Refresh Data and clean uninstall helper.
- Standalone ESL-flagged plugin (`RD_BushyBusiness.esp`; `Fallout4.esm` only), FOMOD installer with optional `.psc` source scripts, and release documentation.
