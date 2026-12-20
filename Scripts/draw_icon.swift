import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

let arguments = CommandLine.arguments

guard arguments.count == 2 else {
    print("usage: swift Scripts/draw_icon.swift <output.png>")
    exit(1)
}

let outputPath = arguments[1]

let iconImage = makeIconImage(pixelSize: 1024)

try writePNGImage(iconImage, to: outputPath)

func makeIconImage(pixelSize: Int) -> CGImage {
    let side = CGFloat(pixelSize)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let alphaInfo = CGImageAlphaInfo.premultipliedLast.rawValue

    let context = CGContext(
        data: nil,
        width: pixelSize,
        height: pixelSize,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: alphaInfo
    )!

    let tileInset = side * 0.08
    let tileSide = side - tileInset * 2
    let tileRect = CGRect(x: tileInset, y: tileInset, width: tileSide, height: tileSide)
    let tileRadius = side * 0.2
    let tilePath = CGPath(roundedRect: tileRect, cornerWidth: tileRadius, cornerHeight: tileRadius, transform: nil)

    context.addPath(tilePath)
    context.clip()

    let blue = CGColor(red: 0.10, green: 0.45, blue: 0.95, alpha: 1)
    let teal = CGColor(red: 0.15, green: 0.80, blue: 0.80, alpha: 1)
    let gradientColors = [blue, teal] as CFArray
    let waterGradient = CGGradient(colorsSpace: colorSpace, colors: gradientColors, locations: [0, 1])!
    let bottomPoint = CGPoint(x: side / 2, y: tileRect.minY)
    let topPoint = CGPoint(x: side / 2, y: tileRect.maxY)

    context.drawLinearGradient(waterGradient, start: bottomPoint, end: topPoint, options: [])

    let highlightColor = CGColor(red: 1, green: 1, blue: 1, alpha: 0.18)
    let highlightRect = CGRect(x: -side * 0.1, y: side * 0.55, width: side * 1.2, height: side * 0.6)

    context.setFillColor(highlightColor)
    context.fillEllipse(in: highlightRect)

    let keyDiameter = side * 0.26
    let keyGap = side * 0.08
    let keyStep = keyDiameter + keyGap
    let gridSide = keyDiameter * 2 + keyGap
    let gridOrigin = (side - gridSide) / 2
    let white = CGColor(red: 1, green: 1, blue: 1, alpha: 0.92)
    let orange = CGColor(red: 1.0, green: 0.62, blue: 0.04, alpha: 1)

    for row in 0..<2 {
        for column in 0..<2 {
            let keyX = gridOrigin + CGFloat(column) * keyStep
            let keyY = gridOrigin + CGFloat(row) * keyStep
            let keyRect = CGRect(x: keyX, y: keyY, width: keyDiameter, height: keyDiameter)
            let isEqualsKey = row == 0 && column == 1
            let keyColor = isEqualsKey ? orange : white

            context.setFillColor(keyColor)
            context.fillEllipse(in: keyRect)
        }
    }

    return context.makeImage()!
}

func writePNGImage(_ image: CGImage, to path: String) throws {
    let fileURL = URL(fileURLWithPath: path) as CFURL
    let pngType = UTType.png.identifier as CFString

    guard let destination = CGImageDestinationCreateWithURL(fileURL, pngType, 1, nil) else {
        throw CocoaError(.fileWriteUnknown)
    }

    CGImageDestinationAddImage(destination, image, nil)

    let didWrite = CGImageDestinationFinalize(destination)

    if !didWrite {
        throw CocoaError(.fileWriteUnknown)
    }
}
