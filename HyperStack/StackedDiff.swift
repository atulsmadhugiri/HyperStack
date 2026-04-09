import Foundation

struct StackedDiff: Codable {
  let prev: String?
  let branch: String
  let sha: String
  let next: String?
  let mr: URL?
  let description: String
}
