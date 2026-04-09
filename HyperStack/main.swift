import ArgumentParser
import Foundation

struct StackedDiffTool: ParsableCommand {
  @Argument(help: "The name of the stack to print structure of.")
  var stackName: String

  func run() throws {
    let fileManager = FileManager.default
    let currentPath = fileManager.currentDirectoryPath
    let stackedDirectory = URL(fileURLWithPath: currentPath)
      .appendingPathComponent(".git")
      .appendingPathComponent("stacked")
      .appendingPathComponent(stackName)

    guard fileManager.fileExists(atPath: stackedDirectory.path) else {
      print("Stacked directory not found at \(stackedDirectory.path)")
      throw ExitCode.failure
    }

    let diffs = loadStackedDiffs(from: stackedDirectory)
    let orderedDiffs = orderDiffs(diffs)
    let formattedOutput = formatDiffs(orderedDiffs)

    print(formattedOutput)
  }
}

StackedDiffTool.main()
