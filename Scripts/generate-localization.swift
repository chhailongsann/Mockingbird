//
//  generate-localization.swift
//  Mockingbird
//
//  Created by Chhailong Sann on 21/12/26.
//

import Foundation

// MARK: - Models

struct CatalogError: Error, CustomStringConvertible {
  let description: String
}

struct Entry {
  let key: String
  let identifier: String
  let comment: String
  let isPlural: Bool
}

struct Catalog {
  let tableName: String
  let namespace: String?
  let fileURL: URL
  let entries: [Entry]
}

// MARK: - Swift identifier and literal helpers

private let swiftKeywords: Set<String> = [
  "associatedtype", "class", "deinit", "enum", "extension", "fileprivate", "func",
  "import", "init", "inout", "internal", "let", "open", "operator", "private",
  "precedencegroup", "protocol", "public", "rethrows", "static", "struct", "subscript",
  "typealias", "var", "break", "case", "continue", "default", "defer", "do", "else",
  "fallthrough", "for", "guard", "if", "in", "repeat", "return", "switch", "where",
  "while", "as", "Any", "catch", "false", "is", "nil", "super", "self", "Self",
  "throw", "throws", "true", "try", "associativity", "convenience", "dynamic", "didSet",
  "final", "get", "infix", "indirect", "lazy", "left", "mutating", "none", "nonmutating",
  "optional", "override", " postfix", "precedence", "prefix", "Protocol", "required", "right",
  "set", "Type", "unowned", "weak", "willSet"
]

func swiftIdentifier(from value: String) throws -> String {
  let words = value.split { !$0.isLetter && !$0.isNumber }
  guard !words.isEmpty else {
    throw CatalogError(description: "'\(value)' cannot be converted to a Swift identifier.")
  }
  
  var result = ""
  for (index, word) in words.enumerated() {
    let part = String(word)
    if index == 0 {
      result += part.prefix(1).lowercased() + part.dropFirst()
    } else {
      result += part.prefix(1).uppercased() + part.dropFirst()
    }
  }
  
  if let first = result.first, first.isNumber {
    result = "_" + result
  }
  
  return swiftKeywords.contains(result) ? "`\(result)`" : result
}

func unescapedIdentifier(_ identifier: String) -> String {
  identifier.replacingOccurrences(of: "`", with: "")
}

func swiftTypeIdentifier(from value: String) throws -> String {
  let identifier = unescapedIdentifier(try swiftIdentifier(from: value))
  let typeName = identifier.prefix(1).uppercased() + identifier.dropFirst()
  return swiftKeywords.contains(typeName) ? "`\(typeName)`" : typeName
}

func swiftString(_ value: String) -> String {
  // JSON string escaping is compatible with Swift string-literal escaping for
  // the catalog keys, comments, and table names emitted by this generator.
  let data = try! JSONSerialization.data(withJSONObject: [value], options: [.fragmentsAllowed])
  let encoded = String(data: data, encoding: .utf8)!
  return String(encoded.dropFirst().dropLast())
}

// MARK: - Catalog parsing

func readEntries(from url: URL) throws -> [Entry] {
  let data = try Data(contentsOf: url)
  guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
        let strings = root["strings"] as? [String: Any] else {
    throw CatalogError(description: "\(url.lastPathComponent) does not contain a valid 'strings' dictionary.")
  }
  
  var entries: [Entry] = []
  var usedIdentifiers: Set<String> = []
  
  for key in strings.keys.sorted() {
    guard let definition = strings[key] as? [String: Any] else { continue }
    
    let identifier = try swiftIdentifier(from: key)
    let normalizedIdentifier = unescapedIdentifier(identifier)
    guard usedIdentifiers.insert(normalizedIdentifier).inserted else {
      throw CatalogError(description: "In \(url.lastPathComponent), multiple keys generate the Swift identifier '\(identifier)'.")
    }
    
    let comment = definition["comment"] as? String ?? ""
    let localizations = definition["localizations"] as? [String: Any] ?? [:]
    var hasPlural = false
    
    for (language, localizationValue) in localizations {
      guard let localization = localizationValue as? [String: Any] else { continue }
      
      if let variations = localization["variations"] as? [String: Any] {
        let unsupported = variations.keys.filter { $0 != "plural" }
        guard unsupported.isEmpty else {
          throw CatalogError(description: "Key '\(key)' in \(url.lastPathComponent) uses unsupported variation(s): \(unsupported.sorted().joined(separator: ", ")).")
        }
        
        if let plural = variations["plural"] as? [String: Any] {
          hasPlural = true
          for (category, categoryValue) in plural {
            guard let categoryObject = categoryValue as? [String: Any],
                  let unit = categoryObject["stringUnit"] as? [String: Any],
                  unit["value"] is String else {
              throw CatalogError(description: "Malformed plural category '\(category)' for key '\(key)' in language '\(language)'.")
            }
          }
        }
      } else if let unit = localization["stringUnit"] as? [String: Any] {
        guard unit["value"] is String else {
          throw CatalogError(description: "Key '\(key)' has a non-string value in language '\(language)'.")
        }
      }
    }
    
    entries.append(Entry(key: key, identifier: identifier, comment: comment, isPlural: hasPlural))
  }
  
  return entries
}

func discoverCatalogs(in directory: URL) throws -> [Catalog] {
  var isDirectory: ObjCBool = false
  guard FileManager.default.fileExists(atPath: directory.path, isDirectory: &isDirectory), isDirectory.boolValue else {
    throw CatalogError(description: "Input path must be an existing directory: \(directory.path)")
  }
  
  guard let enumerator = FileManager.default.enumerator(
    at: directory,
    includingPropertiesForKeys: [.isRegularFileKey],
    options: [.skipsHiddenFiles]
  ) else {
    throw CatalogError(description: "Could not read input directory: \(directory.path)")
  }
  
  var urls: [URL] = []
  for case let url as URL in enumerator where url.pathExtension == "xcstrings" {
    let values = try url.resourceValues(forKeys: [.isRegularFileKey])
    if values.isRegularFile == true {
      urls.append(url)
    }
  }
  
  guard !urls.isEmpty else {
    throw CatalogError(description: "No .xcstrings files were found in \(directory.path)")
  }
  
  urls.sort { $0.path.localizedStandardCompare($1.path) == .orderedAscending }
  
  var seenTableNames: Set<String> = []
  var catalogs: [Catalog] = []
  
  for url in urls {
    let tableName = url.deletingPathExtension().lastPathComponent
    guard seenTableNames.insert(tableName).inserted else {
      throw CatalogError(description: "More than one catalog is named '\(tableName)'. Catalog filenames must be unique because they become localization table names.")
    }
    
    let namespace: String?
    if tableName == "Localizable" {
      namespace = nil
    } else {
      namespace = try swiftTypeIdentifier(from: tableName)
    }
    
    catalogs.append(Catalog(
      tableName: tableName,
      namespace: namespace,
      fileURL: url,
      entries: try readEntries(from: url)
    ))
  }
  
  var seenNamespaces: Set<String> = []
  for catalog in catalogs {
    if let namespace = catalog.namespace {
      let normalized = unescapedIdentifier(namespace)
      guard seenNamespaces.insert(normalized).inserted else {
        throw CatalogError(description: "Multiple catalog filenames generate the same namespace '\(namespace)'.")
      }
      guard normalized != "Localizable" else {
        throw CatalogError(description: "Catalog '\(catalog.tableName)' conflicts with the root Localizable namespace. Rename the catalog file.")
      }
    }
  }
  
  return catalogs
}

// MARK: - Source generation

func render(entry: Entry, tableName: String, indentation: String) -> [String] {
  let key = swiftString(entry.key)
  let table = swiftString(tableName)
  let comment = swiftString(entry.comment)
  
  if entry.isPlural {
    return [
      "\(indentation)static func \(entry.identifier)(_ count: Int) -> String {",
      "\(indentation)    let format = NSLocalizedString(",
      "\(indentation)        \(key),",
      "\(indentation)        tableName: \(table),",
      "\(indentation)        bundle: .main,",
      "\(indentation)        value: \(key),",
      "\(indentation)        comment: \(comment)",
      "\(indentation)    )",
      "\(indentation)    return String.localizedStringWithFormat(format, count)",
      "\(indentation)}"
    ]
  }
  
  return [
    "\(indentation)static var \(entry.identifier): String {",
    "\(indentation)    NSLocalizedString(",
    "\(indentation)        \(key),",
    "\(indentation)        tableName: \(table),",
    "\(indentation)        bundle: .main,",
    "\(indentation)        value: \(key),",
    "\(indentation)        comment: \(comment)",
    "\(indentation)    )",
    "\(indentation)}"
  ]
}

func generate(catalogs: [Catalog]) -> String {
  var lines = [
    "//",
    "//  Localization.swift",
    "//  Generated automatically. Do not edit.",
    "//",
    "",
    "import Foundation",
    "",
    "enum Localizable {"
  ]
  
  for catalog in catalogs where catalog.namespace == nil {
    for entry in catalog.entries {
      lines += render(entry: entry, tableName: catalog.tableName, indentation: "    ")
      lines.append("")
    }
  }
  
  for catalog in catalogs where catalog.namespace != nil {
    let namespace = catalog.namespace!
    lines += ["    enum \(namespace) {"]
    for entry in catalog.entries {
      lines += render(entry: entry, tableName: catalog.tableName, indentation: "        ")
      lines.append("")
    }
    lines += ["    }", ""]
  }
  
  lines += ["}", ""]
  return lines.joined(separator: "\n")
}

// MARK: - Command line

func main() throws {
  let arguments = CommandLine.arguments
  guard arguments.count == 3 else {
    throw CatalogError(description: "Usage: swift main.swift <input-directory> <output.swift>")
  }
  
  let inputURL = URL(fileURLWithPath: arguments[1], isDirectory: true)
  let outputURL = URL(fileURLWithPath: arguments[2])
  
  let catalogs = try discoverCatalogs(in: inputURL)
  let source = generate(catalogs: catalogs)
  
  try FileManager.default.createDirectory(
    at: outputURL.deletingLastPathComponent(),
    withIntermediateDirectories: true
  )
  
  // Avoid touching the output when generated content has not changed.
  if let existing = try? String(contentsOf: outputURL, encoding: .utf8), existing == source {
    print("Localization is up to date (\(catalogs.count) catalogs).")
    return
  }
  
  try source.write(to: outputURL, atomically: true, encoding: .utf8)
  let entryCount = catalogs.reduce(0) { $0 + $1.entries.count }
  print("Generated \(entryCount) localization symbols from \(catalogs.count) catalogs: \(outputURL.path)")
}

do {
    try main()
} catch {
    fputs("Localization generation failed: \(error)\n", stderr)
    exit(1)
}
