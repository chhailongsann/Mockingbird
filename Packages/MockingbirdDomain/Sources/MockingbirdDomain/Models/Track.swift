import Foundation

/// A library-level representation of a musical recording.
///
/// A Track describes the recording and its catalog metadata. It deliberately
/// does not contain a file URL, codec, sample rate, bit depth, or embedded
/// lyrics. Those belong to a separate MusicFile/source representation because
/// one Track may have multiple files (for example, FLAC and ALAC versions).
public struct Track: Identifiable, Codable, Hashable, Sendable {
    public let id: TrackID

    // MARK: - Descriptive metadata

    public let title: String
    public let sortTitle: String?

    /// The primary performing artists, in display order.
    public let artistIDs: [ArtistID]

    /// The album-level artist(s), which may differ from the track performers.
    public let albumArtistIDs: [ArtistID]

    public let albumID: AlbumID?
    public let trackNumber: Int?
    public let totalTracks: Int?
    public let discNumber: Int?
    public let totalDiscs: Int?
    public let releaseYear: Int?
    public let genres: [String]

    // MARK: - Additional metadata

    public let composer: String?
    public let grouping: String?
    public let comment: String?
    public let isrc: String?

    /// Duration in seconds. May be nil when it cannot be determined.
    public let duration: TimeInterval?

    // MARK: - Library metadata

    public let dateAdded: Date
    public let dateModified: Date

    public init(
        id: TrackID = UUID(),
        title: String,
        sortTitle: String? = nil,
        artistIDs: [ArtistID] = [],
        albumArtistIDs: [ArtistID] = [],
        albumID: AlbumID? = nil,
        trackNumber: Int? = nil,
        totalTracks: Int? = nil,
        discNumber: Int? = nil,
        totalDiscs: Int? = nil,
        releaseYear: Int? = nil,
        genres: [String] = [],
        composer: String? = nil,
        grouping: String? = nil,
        comment: String? = nil,
        isrc: String? = nil,
        duration: TimeInterval? = nil,
        dateAdded: Date = .now,
        dateModified: Date = .now
    ) {
        self.id = id
        self.title = title
        self.sortTitle = sortTitle
        self.artistIDs = artistIDs
        self.albumArtistIDs = albumArtistIDs
        self.albumID = albumID
        self.trackNumber = trackNumber
        self.totalTracks = totalTracks
        self.discNumber = discNumber
        self.totalDiscs = totalDiscs
        self.releaseYear = releaseYear
        self.genres = genres
        self.composer = composer
        self.grouping = grouping
        self.comment = comment
        self.isrc = isrc
        self.duration = duration
        self.dateAdded = dateAdded
        self.dateModified = dateModified
    }
}

// MARK: - Domain identifiers

public typealias TrackID = UUID
public typealias AlbumID = UUID
public typealias ArtistID = UUID
