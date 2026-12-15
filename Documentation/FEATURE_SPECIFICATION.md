# Mockingbird — Feature & Technical Specification

**Status:** Initial product specification  
**Platform:** iOS 26.0+  
**Product type:** Local-first music player  
**UI:** SwiftUI  
**Language:** Swift  
**Dependency management:** Swift Package Manager

## 1. Product definition

Mockingbird is a premium, local-first iOS music player for people who value their personal music collections and high-quality audio playback.

The first release prioritizes reliable local playback, practical library management, and a polished native experience. It is not a streaming service.

### Product principles

- Local-first: the listener's own music collection is central.
- Audio-focused: prioritize reliable playback and lossless-format support.
- Native by design: use modern iOS interaction patterns and platform capabilities.
- Thoughtful simplicity: keep the interface focused on music and useful information.
- Transparent diagnostics: distinguish source-file properties from actual playback and output properties.

## 2. Confirmed product decisions

| Decision | Selection |
|---|---|
| First-release scope | Minimal |
| Minimum deployment target | iOS 26.0 |
| Lyrics | Embedded lyrics only |
| Music storage | Both copied and externally referenced files |
| Import behavior | Ask the user for each import |
| Equalizer | Advanced parametric EQ |
| EQ bands | 10 bands |
| Audio information | Expert-level diagnostics |
| Audio engine | Native-hybrid |

### Import behavior

For each import operation, ask the user whether to:

1. Copy the selected music into Mockingbird-managed app storage; or
2. Reference the original files in their existing location.

Do not silently select a mode based on a remembered default. The user makes the choice for each import operation.

## 3. Prioritized feature scope

### P0 — Core MVP

#### 3.1 Import and storage

- Import individual files and folders through supported Files/document-picker workflows.
- Copy mode: copy selected files into app-managed storage and make them available offline.
- Reference mode: retain access to original files using security-scoped access and bookmarks where supported.
- Store library metadata independently of file location.
- Detect unavailable or disconnected external files.
- Provide a relink/recovery workflow for invalid references.
- Detect duplicate imports and avoid accidental duplicate library entries.
- Preserve embedded metadata and artwork.

#### 3.2 Initial audio formats

Target support for:

- FLAC
- ALAC
- WAV
- AIFF
- MP3
- AAC / M4A

Decoder and container compatibility must be validated with representative test files. Additional formats are not part of the initial commitment.

#### 3.3 Music library

- Browse songs, albums, artists, genres, and folders.
- Recently added and recently played views.
- Favorites.
- Search across track, artist, and album metadata.
- Sorting and filtering.
- Album artwork and metadata display.
- Missing/unavailable-file indicators.

#### 3.4 Playback

- Play, pause, seek, previous, and next.
- Playback queue.
- Shuffle and repeat.
- Background playback.
- Lock Screen and remote controls.
- Headphone control support where provided by the platform.
- Audio interruption and route-change handling.
- Playback restoration after app relaunch where appropriate.
- Gapless playback, subject to implementation and format-specific validation.

#### 3.5 Now Playing

- Album artwork.
- Track, artist, and album information.
- Playback timeline and controls.
- Favorite action.
- Queue access.
- Lyrics access.
- Audio diagnostics access.

#### 3.6 Collection management

- Create and delete playlists.
- Add and remove tracks.
- Reorder playlist tracks.
- Add and remove favorites.
- Recently played history.

### P1 — Advanced first-release features

These are intended for the first release after the core playback and library foundations are stable.

#### 3.7 Ten-band parametric equalizer

Provide ten independently configurable EQ bands.

Each band should support, as appropriate to its selected filter type:

- Frequency
- Gain
- Q factor
- Filter type
- Enable/disable

Initial filter types:

- Peak / Bell
- Low Shelf
- High Shelf
- Low Pass
- High Pass
- Notch

Additional controls:

- Global preamp
- Enable/disable entire EQ
- Save and load user presets
- Reset to flat response

Default state: EQ disabled, with a flat response. DSP must provide suitable headroom and clipping protection. EQ processing must be bypassable without changing the source file.

#### 3.8 Expert audio information

Expose a technical information panel from Now Playing. Organize information into distinct groups:

**Source information**
- Container/format
- Sample rate
- Bit depth, when available
- Channel count/layout, when available
- Bitrate, when meaningful and available
- Duration

**Decoder and playback information**
- Decoder in use
- Playback state
- Active processing, including EQ state
- ReplayGain state if introduced later
- Relevant playback diagnostics exposed by the implementation

**Output information**
- Current output route
- Output device name when exposed by iOS
- Output sample rate and channel information only when reliably observable
- Audio-session state

Clearly distinguish source properties, decoder/playback properties, and output properties. Represent unavailable information as unavailable; do not infer or fabricate hardware output values. Do not claim bit-perfect playback unless it can be technically verified.

#### 3.9 Embedded lyrics

- Extract embedded lyrics from supported metadata/container formats.
- Display plain unsynchronized lyrics.
- Display synchronized lyrics when embedded timestamps are present.
- Highlight the current line when synchronization data is available.
- Handle missing or malformed lyrics gracefully.

External LRC files and online lyrics retrieval are out of scope for the first release.

### P2 — Future candidates

Not committed to the initial release:

- Smart playlists
- External LRC files
- ReplayGain
- Metadata and artwork editor
- Advanced listening statistics
- Additional format investigation (OGG, Opus, DSD)
- Library metadata backup and restore
- Custom themes

## 4. Navigation proposal

Five primary destinations:

- Home
- Library
- Playlists
- Search
- Settings

A persistent mini player sits above the tab bar. Tapping it opens the full Now Playing experience.

Settings sections:

- Audio and equalizer
- Library and storage
- Appearance
- Playback
- About Mockingbird

## 5. Technical direction

### 5.1 Native-hybrid audio engine

Use Apple's native audio infrastructure for platform integration, while using dedicated components where the product requires format decoding or DSP beyond the native path.

**Native responsibilities**
- Audio session configuration and lifecycle
- Background audio integration
- System media controls and Now Playing metadata
- Audio route observation and interruption handling
- Integration with supported iOS audio output routes

**Dedicated components**
- Format decoders for formats not adequately supported by the chosen native playback path
- Audio pipeline coordination
- Ten-band parametric EQ DSP
- Playback format and processing diagnostics

Keep the playback coordinator independent of SwiftUI view lifecycle. Define clear interfaces between queue/state management, decoding, DSP, and platform audio output. Validate format transitions, interruption recovery, gapless behavior, and output-route changes on real devices.

Do not promise exclusive-mode or bit-perfect output: iOS controls important parts of the audio pipeline, and observable output details may be limited.

### 5.2 Persistence and domain boundaries

Current architectural direction:

- GRDB / SQLite for library persistence.
- Swift Concurrency for asynchronous work.
- Swift Package Manager for dependency management.
- Feature-based MVVM for the presentation layer.

Keep domain models and contracts independent from SwiftUI and database implementation details. Views should consume application-facing services rather than directly accessing database or audio internals.

### 5.3 Initial module responsibilities

- **MockingbirdApp:** SwiftUI app entry point, navigation, dependency composition.
- **MockingbirdDomain:** music entities, value types, and repository/service contracts.
- **MockingbirdDatabase:** GRDB persistence, records, migrations, query implementations.
- **MockingbirdLibrary:** importing, file access, metadata extraction coordination, scanning, indexing.
- **MockingbirdAudio:** playback coordination, queue, audio session, decoder integration, DSP, system media controls.
- **MockingbirdDesignSystem:** design tokens, reusable components, and brand assets.

These are responsibility boundaries; final package dependencies and manifests will be defined in the architecture design.

## 6. Proposed implementation sequence

1. Foundation: domain models, persistence schema, package boundaries.
2. Import and library: Files integration, copy/reference storage, metadata extraction, indexing, browsing.
3. Playback engine: decoder integration, queue, background playback, interruptions, route changes, gapless validation.
4. Core interface: Home, Library, Now Playing, Playlists, Search.
5. Advanced audio: parametric EQ and expert diagnostics.
6. Embedded lyrics and final polish: synchronization, accessibility, performance, testing.

## 7. MVP acceptance criteria

- Import and play representative FLAC, ALAC, WAV, AIFF, MP3, and AAC/M4A files.
- Browse songs, albums, artists, and playlists.
- Play in the background with Lock Screen controls.
- Maintain queue state across track changes.
- Validate gapless playback with consecutive test tracks and document limitations.
- Support both copied and referenced files.
- Ask the user to choose copy or reference for each import operation.
- Recover gracefully from unavailable external files.
- Apply and bypass the ten-band parametric EQ.
- Display accurate source and playback diagnostics, and only report output properties that can be observed reliably.
- Display embedded synchronized and unsynchronized lyrics.
- Preserve library and playlist data across app relaunches.

## 8. Open engineering questions

These require investigation or explicit design decisions before implementation:

- Which decoder libraries and licenses are suitable for the required formats?
- Which native audio graph/output approach best supports the hybrid pipeline and gapless requirements?
- How will the ten-band DSP be implemented, tested, and performance-profiled?
- Which output properties can iOS expose reliably across built-in, Bluetooth, and USB DAC routes?
- What exact folder-selection and security-scoped bookmark workflows are supported for external storage on iOS 26?

## 9. Scope discipline

The minimal first release should not expand into streaming, accounts, social features, cloud synchronization, online lyrics, or a large set of secondary library tools. Prioritize a reliable local library and playback experience before adding optional capabilities.
