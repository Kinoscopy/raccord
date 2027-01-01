import Foundation
import WebKit
import AppKit
@main struct T {
  @MainActor static func main() async {
    _ = NSApplication.shared
    let config=WKWebViewConfiguration()
    config.websiteDataStore=WKWebsiteDataStore.nonPersistent()
    let web=WKWebView(frame:NSRect(x:0,y:0,width:1220,height:840),configuration:config)
    func read(_ file:String) throws ->String {try String(contentsOfFile:file,encoding:.utf8)}
    do {
      let url=URL(fileURLWithPath:CommandLine.arguments[1]).standardizedFileURL
      web.loadFileURL(url,allowingReadAccessTo:url)
      for _ in 0..<120 { try await Task.sleep(nanoseconds:100_000_000); if !web.isLoading {break} }
      let test=try read(CommandLine.arguments[2])
      let result=try await web.callAsyncJavaScript(test,arguments:[:],in:nil,contentWorld:.page)
      print(result ?? "(vide)")
      if CommandLine.arguments.count>3 {
        let shot=try await web.takeSnapshot(configuration:nil)
        if let data=shot.tiffRepresentation,let rep=NSBitmapImageRep(data:data),let png=rep.representation(using:.png,properties:[:]){
          try png.write(to: URL(fileURLWithPath:CommandLine.arguments[3]))
        }
      }
      exit(0)
    } catch {print("Échec du test",error, (error as NSError).userInfo);exit(1)}
  }
}
