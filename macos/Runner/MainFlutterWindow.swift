import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.setContentSize(NSSize(width: 1100, height: 700))
    self.minSize = NSSize(width: 800, height: 500)
    self.title = "CleanMac"

    // Setup method channel
    let channel = FlutterMethodChannel(
      name: "com.cleanmac/disk_info",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    )

    let diskHandler = DiskInfoHandler()

    channel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
      switch call.method {
      case "getDiskInfo":
        diskHandler.getDiskInfo(result: result)
      case "getDirectorySize":
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Path required", details: nil))
          return
        }
        diskHandler.getDirectorySize(path: path, result: result)
      case "scanDirectory":
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Path required", details: nil))
          return
        }
        let maxDepth = args["maxDepth"] as? Int ?? 3
        diskHandler.scanDirectory(path: path, maxDepth: maxDepth, result: result)
      case "findLargeFiles":
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Path required", details: nil))
          return
        }
        let minSize = args["minSizeBytes"] as? Int ?? 104857600
        diskHandler.findLargeFiles(path: path, minSizeBytes: minSize, result: result)
      case "deleteItems":
        guard let args = call.arguments as? [String: Any],
              let paths = args["paths"] as? [String] else {
          result(FlutterError(code: "INVALID_ARGS", message: "Paths required", details: nil))
          return
        }
        let moveToTrash = args["moveToTrash"] as? Bool ?? true
        diskHandler.deleteItems(paths: paths, moveToTrash: moveToTrash, result: result)
      case "expandTildePath":
        guard let args = call.arguments as? [String: Any],
              let path = args["path"] as? String else {
          result(FlutterError(code: "INVALID_ARGS", message: "Path required", details: nil))
          return
        }
        let expanded = NSString(string: path).expandingTildeInPath
        result(expanded)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    RegisterGeneratedPlugins(registry: flutterViewController)
    super.awakeFromNib()
  }
}

class DiskInfoHandler {
  private let fileManager = FileManager.default

  func getDiskInfo(result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      do {
        let homeDir = NSHomeDirectory()
        let attrs = try FileManager.default.attributesOfFileSystem(forPath: homeDir)

        let totalSpace = (attrs[.systemSize] as? Int64) ?? 0
        let freeSpace = (attrs[.systemFreeSize] as? Int64) ?? 0
        let usedSpace = totalSpace - freeSpace

        let info: [String: Any] = [
          "totalSpace": totalSpace,
          "freeSpace": freeSpace,
          "usedSpace": usedSpace,
          "homeDirectory": homeDir,
        ]

        DispatchQueue.main.async {
          result(info)
        }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "DISK_ERROR", message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  func getDirectorySize(path: String, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let expandedPath = NSString(string: path).expandingTildeInPath
      let size = self.calculateDirectorySize(atPath: expandedPath)
      DispatchQueue.main.async {
        result(size)
      }
    }
  }

  func scanDirectory(path: String, maxDepth: Int, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let expandedPath = NSString(string: path).expandingTildeInPath
      var items: [[String: Any]] = []

      guard let contents = try? FileManager.default.contentsOfDirectory(atPath: expandedPath) else {
        DispatchQueue.main.async {
          result(items)
        }
        return
      }

      for item in contents {
        if item.hasPrefix(".") && item != ".Trash" { continue }

        let fullPath = (expandedPath as NSString).appendingPathComponent(item)
        var isDir: ObjCBool = false

        guard FileManager.default.fileExists(atPath: fullPath, isDirectory: &isDir) else { continue }

        let size = isDir.boolValue ? self.calculateDirectorySize(atPath: fullPath) : self.getFileSize(atPath: fullPath)

        if size > 0 {
          items.append([
            "name": item,
            "path": fullPath,
            "size": size,
            "isDirectory": isDir.boolValue,
          ])
        }
      }

      items.sort { ($0["size"] as? Int64 ?? 0) > ($1["size"] as? Int64 ?? 0) }

      DispatchQueue.main.async {
        result(items)
      }
    }
  }

  func findLargeFiles(path: String, minSizeBytes: Int, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let expandedPath = NSString(string: path).expandingTildeInPath
      var largeFiles: [[String: Any]] = []

      let enumerator = FileManager.default.enumerator(
        at: URL(fileURLWithPath: expandedPath),
        includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey, .contentModificationDateKey],
        options: [.skipsHiddenFiles],
        errorHandler: nil
      )

      while let fileURL = enumerator?.nextObject() as? URL {
        guard let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey, .contentModificationDateKey]),
              let isDirectory = resourceValues.isDirectory,
              !isDirectory,
              let fileSize = resourceValues.fileSize,
              fileSize >= minSizeBytes else { continue }

        let modDate = resourceValues.contentModificationDate ?? Date()

        largeFiles.append([
          "name": fileURL.lastPathComponent,
          "path": fileURL.path,
          "size": Int64(fileSize),
          "modifiedDate": ISO8601DateFormatter().string(from: modDate),
          "extension": fileURL.pathExtension,
        ])
      }

      largeFiles.sort { ($0["size"] as? Int64 ?? 0) > ($1["size"] as? Int64 ?? 0) }

      // Limit to top 500
      let limited = Array(largeFiles.prefix(500))

      DispatchQueue.main.async {
        result(limited)
      }
    }
  }

  func deleteItems(paths: [String], moveToTrash: Bool, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      var success = true

      for path in paths {
        let expandedPath = NSString(string: path).expandingTildeInPath
        let url = URL(fileURLWithPath: expandedPath)

        do {
          if moveToTrash {
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
          } else {
            try FileManager.default.removeItem(at: url)
          }
        } catch {
          print("Failed to delete \(path): \(error)")
          success = false
        }
      }

      DispatchQueue.main.async {
        result(success)
      }
    }
  }

  // MARK: - Private Helpers

  private func calculateDirectorySize(atPath path: String) -> Int64 {
    var totalSize: Int64 = 0

    let enumerator = FileManager.default.enumerator(
      at: URL(fileURLWithPath: path),
      includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
      options: [.skipsHiddenFiles],
      errorHandler: nil
    )

    while let fileURL = enumerator?.nextObject() as? URL {
      guard let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey]),
            let isDirectory = resourceValues.isDirectory,
            !isDirectory,
            let fileSize = resourceValues.fileSize else { continue }
      totalSize += Int64(fileSize)
    }

    return totalSize
  }

  private func getFileSize(atPath path: String) -> Int64 {
    guard let attrs = try? FileManager.default.attributesOfItem(atPath: path),
          let size = attrs[.size] as? Int64 else { return 0 }
    return size
  }
}
