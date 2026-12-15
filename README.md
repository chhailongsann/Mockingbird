# Mockingbird

A premium, local-first iOS music player focused on high-fidelity audio playback, thoughtful library management, and a refined listening experience.

## Project vision

Mockingbird is being designed for people who care about their music library and how it sounds. It puts locally owned music first, with a clean native iOS experience and practical tools for managing and enjoying a personal collection.

This is not intended to be a streaming service.

## Platform

- **Platform:** iOS
- **Minimum deployment target:** iOS 26.0
- **Language:** Swift
- **UI framework:** SwiftUI
- **Dependency management:** Swift Package Manager

Mockingbird will target iOS 26 and later. Earlier iOS versions are intentionally out of scope.

## Product principles

- **Local-first:** The listener's own music library is the center of the experience.
- **Audio-focused:** Prioritize reliable playback and support for lossless formats.
- **Native by design:** Use modern iOS interaction patterns and platform capabilities.
- **Thoughtful simplicity:** Keep the interface focused on music, artwork, and useful metadata.
- **Transparent playback:** Make playback and output information understandable without making unsupported claims about bit-perfect output.

## Planned capabilities

- Import music from the Files app and supported external storage.
- Organize and browse tracks, albums, artists, and playlists.
- Support common local formats, including FLAC, ALAC, WAV, and AIFF.
- Background playback and Lock Screen / remote controls.
- Queue management, shuffle, repeat, and gapless playback.
- Read embedded metadata and album artwork.
- Work with USB-C audio DACs through iOS audio routing.
- Optional audio tools such as equalization and ReplayGain, designed to remain off unless enabled.

These are product goals, not a claim that every feature is already implemented.

## Technical direction

The implementation will be developed around clear boundaries between the music domain, library management, and audio playback. The playback system should operate independently of SwiftUI view lifecycles, while the interface observes application-level playback state.

The detailed architecture, module boundaries, persistence strategy, and audio-decoding approach will be documented as they are finalized.

## Design direction

- Dark-first visual identity.
- Premium, restrained presentation.
- Music artwork and metadata take priority over decoration.
- Native iOS controls and accessibility support.
- A distinctive Mockingbird brand identity.

## Project status

**Early planning / foundation stage.** Product direction and the iOS 26 minimum deployment target have been established. Architecture and implementation are the next steps.

## Repository

This repository contains the source code and project documentation for Mockingbird.
