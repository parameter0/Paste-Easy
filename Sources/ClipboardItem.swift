import Foundation

enum ClipboardContent {
    case text(String)
    case image(Data)
}

enum ClipboardItemKind: String, Codable {
    case text
    case image
}

struct ClipboardItem: Identifiable, Codable, Equatable {
    let id: UUID
    let kind: ClipboardItemKind
    let content: String?
    let imageFileName: String?
    let fingerprint: String?
    let copiedAt: Date

    init(id: UUID = UUID(), content: String, copiedAt: Date = Date()) {
        self.id = id
        self.kind = .text
        self.content = content
        self.imageFileName = nil
        self.fingerprint = nil
        self.copiedAt = copiedAt
    }

    init(id: UUID = UUID(), imageFileName: String, fingerprint: String, copiedAt: Date = Date()) {
        self.id = id
        self.kind = .image
        self.content = nil
        self.imageFileName = imageFileName
        self.fingerprint = fingerprint
        self.copiedAt = copiedAt
    }

    var isImage: Bool {
        kind == .image
    }

    var textContent: String? {
        guard kind == .text else {
            return nil
        }
        return content
    }

    var preview: String {
        guard let content else {
            return "Image"
        }

        let flattened = content
            .replacingOccurrences(of: "\n", with: " ⏎ ")
            .replacingOccurrences(of: "\t", with: "    ")
        if flattened.count <= 96 {
            return flattened
        }
        return String(flattened.prefix(96)) + "…"
    }

    var searchText: String {
        textContent ?? "Image"
    }

    var subtitle: String {
        Self.dateFormatter.string(from: copiedAt)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter
    }()

    private enum CodingKeys: String, CodingKey {
        case id
        case kind
        case content
        case imageFileName
        case fingerprint
        case copiedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        copiedAt = try container.decode(Date.self, forKey: .copiedAt)

        // `kind` was added after the original text-only format. Missing values
        // therefore decode as text so existing history remains usable.
        let decodedKind = try container.decodeIfPresent(ClipboardItemKind.self, forKey: .kind) ?? .text
        kind = decodedKind

        switch decodedKind {
        case .text:
            content = try container.decode(String.self, forKey: .content)
            imageFileName = nil
            fingerprint = nil
        case .image:
            content = nil
            imageFileName = try container.decode(String.self, forKey: .imageFileName)
            fingerprint = try container.decode(String.self, forKey: .fingerprint)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(kind, forKey: .kind)
        try container.encode(copiedAt, forKey: .copiedAt)

        switch kind {
        case .text:
            try container.encode(content, forKey: .content)
        case .image:
            try container.encode(imageFileName, forKey: .imageFileName)
            try container.encode(fingerprint, forKey: .fingerprint)
        }
    }
}
