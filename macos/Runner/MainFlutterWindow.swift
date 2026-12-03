import Cocoa
import FlutterMacOS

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

    super.awakeFromNib()
  }
}
