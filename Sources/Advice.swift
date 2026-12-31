import Foundation

enum Advice {
    static let maximum = ComparisonBrief.maximum

    static func prepare(row: LinkRow, paths: [String], review: Review) -> String? {
        brief(row: row, paths: paths, review: review)?.text
    }

    static func brief(row: LinkRow, paths: [String], review: Review) -> ComparisonBrief? {
        guard (2...maximum).contains(paths.count),
              paths == row.ranked() else { return nil }
        let oldFolders = LinkRow.components(row.original).dropLast().reversed()
        let clues = paths.map { path in
            let folders = path.split(separator: "/").dropLast().reversed()
            var same = 0
            for (a, b) in zip(oldFolders, folders) {
                guard a == b, a != ".", a != ".." else { break }
                same += 1
            }
            return ComparisonBrief.Clue(same: min(32, same), taken: review.inUse(path, except: row.id))
        }
        return ComparisonBrief(clues: clues)
    }
}
