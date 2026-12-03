import Cocoa
import FlutterMacOS
import UniformTypeIdentifiers

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    // Minimum usable size, and let AppKit remember size and position between launches.
    self.title = "ImmunoAtlas"
    self.contentMinSize = NSSize(width: 1100, height: 720)
    if !self.setFrameUsingName("ImmunoAtlasMain") {
      self.setContentSize(NSSize(width: 1280, height: 800))
      self.center()
    }
    self.setFrameAutosaveName("ImmunoAtlasMain")

    RegisterGeneratedPlugins(registry: flutterViewController)

    // The system save dialog for exported images. Returns the chosen path, or nil if cancelled.
    let saveChannel = FlutterMethodChannel(
      name: "immunoatlas/save", binaryMessenger: flutterViewController.engine.binaryMessenger)
    saveChannel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "choosePath", let window = self else {
        result(FlutterMethodNotImplemented)
        return
      }
      let panel = NSSavePanel()
      let name = call.arguments as? String ?? "export.png"
      panel.nameFieldStringValue = name
      if let type = UTType(filenameExtension: (name as NSString).pathExtension) {
        panel.allowedContentTypes = [type]
      }
      panel.beginSheetModal(for: window) { response in
        result(response == .OK ? panel.url?.path : nil)
      }
    }

    super.awakeFromNib()
  }
}
