# Changelog

A running log of player-facing changes to plinko, newest first, grouped by the hour they were made (`## yyyy-MM-dd HH:00 CST`, US Central time, `CDT` in daylight saving time). Each entry splits into Added / Changed / Fixed / Removed; changes only developers see start with "(Development)". When a build is made, a **Build:** line naming it goes at the top of that hour's entry; the build holds every change in that entry and the ones below it.

## 2026-12-22 14:00 CST

### Changed

- (Development) The notes for Claude say new 3D models are requested with a ticket in the blender-ai repository, with a triangle limit.

## 2026-12-17 15:00 CST

### Added

- (Development) Claude's script check after each edit now loads scripts the way the game does, so scripts that use the game's autoloads are no longer reported as broken, and it rejects any code that would grab or move the computer's real mouse pointer during tests (the rule in CLAUDE.md).

## 2026-12-17 14:00 CST

### Added

- (Development) Every edit to a script is now parse-checked by Godot as it is made, CLAUDE.md describes the game and the shared rules for the Godot games (changelog headings in US Central time, never touching saves or user data without asking), Codex has instructions and folders for making new 3D models, and `build.ps1` builds the Windows exe.
