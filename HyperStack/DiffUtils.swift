import Foundation

func loadStackedDiffs(from directory: URL) -> [StackedDiff] {
  guard
    let fileURLs = try? FileManager.default.contentsOfDirectory(
      at: directory,
      includingPropertiesForKeys: nil,
      options: .skipsHiddenFiles
    )
  else { return [] }

  return
    fileURLs
    .filter { $0.pathExtension == "json" }
    .compactMap { url in
      guard
        let data = try? Data(contentsOf: url),
        let diff = try? JSONDecoder().decode(StackedDiff.self, from: data)
      else { return nil }

      return diff
    }
}

func orderDiffs(_ diffs: [StackedDiff]) -> [StackedDiff] {
  let diffDict = Dictionary(uniqueKeysWithValues: diffs.map { ($0.sha, $0) })

  guard
    let head = diffs.first(where: {
      $0.prev.flatMap({ diffDict[$0] }) == nil
    })
  else {
    return diffs
  }

  return Array(
    sequence(first: head) { diff in
      diff.next.flatMap { diffDict[$0] }
    })
}

func formatDiffs(_ diffs: [StackedDiff]) -> String {
  return diffs.map { diff in
    """
    ╭─ Title: \(diff.description)
    │  MR: \(diff.mr?.absoluteString ?? "Local only")
    ╰─ Branch: \(diff.branch)
    """
  }.joined(separator: "\n\n")
}
