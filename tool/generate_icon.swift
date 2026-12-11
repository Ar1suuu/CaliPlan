// Generates the CaliPlan app icon from the brand palette.
//
// Usage: swift tool/generate_icon.swift assets/branding/app_icon_1024.png
// Run from the app/ directory so the font path resolves.
import AppKit
import CoreText

let output = CommandLine.arguments.count > 1
  ? CommandLine.arguments[1]
  : "assets/branding/app_icon_1024.png"

let fontURL = URL(fileURLWithPath: "assets/fonts/PlusJakartaSans-800.ttf")
CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, nil)
let font = NSFont(name: "PlusJakartaSans-ExtraBold", size: 430)
  ?? NSFont.systemFont(ofSize: 430, weight: .heavy)

let canvas: CGFloat = 1024
let bitmap = NSBitmapImageRep(
  bitmapDataPlanes: nil,
  pixelsWide: Int(canvas),
  pixelsHigh: Int(canvas),
  bitsPerSample: 8,
  samplesPerPixel: 4,
  hasAlpha: true,
  isPlanar: false,
  colorSpaceName: .deviceRGB,
  bytesPerRow: 0,
  bitsPerPixel: 0
)!
bitmap.size = NSSize(width: canvas, height: canvas)

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
let context = NSGraphicsContext.current!.cgContext
context.setAllowsAntialiasing(true)

let tile = NSBezierPath(
  roundedRect: NSRect(x: 0, y: 0, width: canvas, height: canvas),
  xRadius: 230,
  yRadius: 230
)
NSColor(srgbRed: 0xA9 / 255, green: 0x50 / 255, blue: 0x38 / 255, alpha: 1)
  .setFill()
tile.fill()

let paragraph = NSMutableParagraphStyle()
paragraph.alignment = .center
let attributes: [NSAttributedString.Key: Any] = [
  .font: font,
  .foregroundColor: NSColor(
    srgbRed: 0xF5 / 255,
    green: 0xF0 / 255,
    blue: 0xE6 / 255,
    alpha: 1
  ),
  .kern: -20,
  .paragraphStyle: paragraph,
]
let mark = NSAttributedString(string: "CP", attributes: attributes)
let markSize = mark.size()
let markRect = NSRect(
  x: 0,
  y: (canvas - markSize.height) / 2 + 30,
  width: canvas,
  height: markSize.height
)
mark.draw(in: markRect)

NSGraphicsContext.restoreGraphicsState()

let png = bitmap.representation(using: .png, properties: [:])!
try png.write(to: URL(fileURLWithPath: output))
print("Wrote \(output)")
