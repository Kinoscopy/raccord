import Foundation

enum Advice {
    static let maximum = ComparisonBrief.maximum

    /// Tri et scores calculés ensemble et conservés lors d'un filtrage visuel.
    static func rankedComparison(row: LinkRow, review: Review) -> (paths: [String], brief: ComparisonBrief?) {
        let options = row.ordered()
        let paths = options.map { $0.path }
        guard options.count >= 2 else { return (paths, nil) }
        let clues = options.map { item in
            ComparisonBrief.Clue(same: item.score, taken: review.inUse(item.path, except: row.id))
        }
        return (paths, ComparisonBrief(clues: clues))
    }

    static func brief(row: LinkRow, paths: [String], review: Review) -> ComparisonBrief? {
        guard (2...maximum).contains(paths.count) else { return nil }
        let comparison = rankedComparison(row: row, review: review)
        return comparison.paths == paths ? comparison.brief : nil
    }
}
