// Runs without a device: scripts/test.sh
import CoreGraphics
import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) { print(ok ? "ok   \(name)" : "FAIL \(name)"); if !ok { failures += 1 } }

check(validHost(" 192.168.1.50 ") == "192.168.1.50", "address is trimmed")
check(validHost("1.2.3.4 9400\nusb 0x1 0x2") == nil, "no injection into the configuration")
check(validHost("") == nil && validHost("-a") == nil && validHost("a b") == nil, "invalid addresses")
check((try? saneConfig(host: "", usbConfig: "USB")) == "USB", "USB configuration")
check((try? saneConfig(host: "10.0.0.2", usbConfig: "USB")) == "tcp 10.0.0.2 9400\n", "Wi-Fi configuration")
check(a4Rect(width: 1248, height: 1783, dpi: 150) == CGRect(x: 0, y: 0, width: 1240, height: 1754), "cut to A4")
check(a4Rect(width: 100, height: 90, dpi: 150) == CGRect(x: 0, y: 0, width: 100, height: 90), "small page stays")
check(printerURI(fromDeviceList: "network socket\ndirect usb://Samsung/C48x%20Series?serial=X1\n")
      == "usb://Samsung/C48x%20Series?serial=X1", "find printer")
check(printerURI(fromDeviceList: "direct usb://Canon/TS7600?serial=1") == nil, "ignore other printers")

let context = CGContext(data: nil, width: 1240, height: 1754, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
let jpeg = try jpegData(context.makeImage()!, dpi: 150)
let document = CGPDFDocument(CGDataProvider(data: try pdfData([jpeg, jpeg], dpi: 150) as CFData)!)!
check(document.numberOfPages == 2, "PDF with two pages")
let box = document.page(at: 1)!.getBoxRect(.mediaBox)
check(abs(box.width - 595.2) < 0.1 && abs(box.height - 841.9) < 0.1, "PDF page is A4")
do { _ = try Tool().run("/bin/sleep", ["20"], limit: 1); check(false, "time limit") } catch { check(error is AppError, "time limit") }
exit(failures == 0 ? 0 : 1)
