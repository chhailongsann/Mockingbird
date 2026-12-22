//
//  Localization.swift
//  Generated automatically. Do not edit.
//

import Foundation

enum Localizable {
    static var appDescription: String {
        NSLocalizedString(
            "appDescription",
            tableName: "Localizable",
            bundle: .main,
            value: "appDescription",
            comment: ""
        )
    }

    static var helloWorld: String {
        NSLocalizedString(
            "helloWorld",
            tableName: "Localizable",
            bundle: .main,
            value: "helloWorld",
            comment: ""
        )
    }

    static var seyha: String {
        NSLocalizedString(
            "seyha",
            tableName: "Localizable",
            bundle: .main,
            value: "seyha",
            comment: ""
        )
    }

    static func totalTracks(_ count: Int) -> String {
        let format = NSLocalizedString(
            "totalTracks",
            tableName: "Localizable",
            bundle: .main,
            value: "totalTracks",
            comment: "the amount of tracks"
        )
        return String.localizedStringWithFormat(format, count)
    }

    static var welcome: String {
        NSLocalizedString(
            "welcome",
            tableName: "Localizable",
            bundle: .main,
            value: "welcome",
            comment: ""
        )
    }

    enum Settings {
        static var equalizer: String {
            NSLocalizedString(
                "equalizer",
                tableName: "Settings",
                bundle: .main,
                value: "equalizer",
                comment: ""
            )
        }

        static var home: String {
            NSLocalizedString(
                "home",
                tableName: "Settings",
                bundle: .main,
                value: "home",
                comment: ""
            )
        }

        static var settings: String {
            NSLocalizedString(
                "settings",
                tableName: "Settings",
                bundle: .main,
                value: "settings",
                comment: ""
            )
        }

    }

}
