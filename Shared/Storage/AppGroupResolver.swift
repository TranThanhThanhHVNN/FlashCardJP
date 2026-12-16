import Foundation

struct AppGroupResolution {
    let groupID: String?
    let containerURL: URL?
    let isUsingAppGroup: Bool
    let source: String
}

enum AppGroupResolver {
    static let defaultGroupID = "group.com.flashcardjp.shared"

    static func resolve() -> AppGroupResolution {
        let candidates = candidateGroupIDs()
        for candidate in candidates {
            if let url = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: candidate.id) {
                return AppGroupResolution(
                    groupID: candidate.id,
                    containerURL: url,
                    isUsingAppGroup: true,
                    source: candidate.source
                )
            }
        }

        let fallback = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return AppGroupResolution(
            groupID: nil,
            containerURL: fallback,
            isUsingAppGroup: false,
            source: "Documents fallback (chưa bật App Group)"
        )
    }

    private static func candidateGroupIDs() -> [(id: String, source: String)] {
        var results: [(id: String, source: String)] = []
        var seen = Set<String>()

        func appendUnique(_ id: String?, source: String) {
            guard let id = id?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty else { return }
            if seen.insert(id).inserted {
                results.append((id, source))
            }
        }

        // 1. Inspect embedded.mobileprovision in current bundle (works for SideStore / AltStore / Ad-Hoc)
        for groupID in extractAppGroupsFromBundle(Bundle.main.bundleURL) {
            appendUnique(groupID, source: "embedded.mobileprovision")
        }

        // 2. If running inside .appex, also inspect parent .app bundle's mobileprovision
        let parentBundleURL = Bundle.main.bundleURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        if parentBundleURL.pathExtension == "app" {
            for groupID in extractAppGroupsFromBundle(parentBundleURL) {
                appendUnique(groupID, source: "Parent .app mobileprovision")
            }
        }

        // 3. Info.plist configured group ID
        if let infoGroup = Bundle.main.object(forInfoDictionaryKey: "AppGroupIdentifier") as? String {
            appendUnique(infoGroup, source: "Info.plist")
        }

        // 4. Hardcoded fallback
        appendUnique(defaultGroupID, source: "Default")

        return results
    }

    private static func extractAppGroupsFromBundle(_ bundleURL: URL) -> [String] {
        let provisionURL = bundleURL.appendingPathComponent("embedded.mobileprovision")
        guard let rawData = try? Data(contentsOf: provisionURL) else {
            return []
        }

        guard let startTag = "<?xml".data(using: .utf8),
              let endTag = "</plist>".data(using: .utf8),
              let startRange = rawData.range(of: startTag),
              let endRange = rawData.range(of: endTag, in: startRange.lowerBound..<rawData.endIndex) else {
            return []
        }

        let plistData = rawData.subdata(in: startRange.lowerBound..<endRange.upperBound)
        guard let plist = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any],
              let entitlements = plist["Entitlements"] as? [String: Any],
              let groups = entitlements["com.apple.security.application-groups"] as? [String] else {
            return []
        }

        return groups
    }
}
