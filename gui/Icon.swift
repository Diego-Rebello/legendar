// Desenha o ícone do app em todos os tamanhos de um .iconset. Rodado por gui/build.sh:
// o ícone sai do código, sem imagem binária no git.
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

// Balão de fala: retângulo arredondado com a ponta embaixo, do lado `tail` (-1 esquerda, 1 direita).
func bubble(_ r: CGRect, radius: CGFloat, tail: CGFloat) -> CGPath {
    let p = CGMutablePath()
    p.addRoundedRect(in: r, cornerWidth: radius, cornerHeight: radius)
    let x = tail < 0 ? r.minX + radius * 1.1 : r.maxX - radius * 1.1
    p.move(to: CGPoint(x: x - 46, y: r.minY + 2))
    p.addLine(to: CGPoint(x: x + tail * 70, y: r.minY - 92))
    p.addLine(to: CGPoint(x: x + 46, y: r.minY + 2))
    p.closeSubpath()
    return p
}

// Coordenadas num quadro de 1024, origem embaixo à esquerda, como no modelo de ícone do macOS.
func draw(_ ctx: CGContext) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!

    // Base com sombra, 824 de lado e cantos de 185, como os ícones do sistema.
    let base = CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerWidth: 185, cornerHeight: 185, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: rgb(0x000000, 0.35))
    ctx.addPath(base)
    ctx.setFillColor(rgb(0x3A3FD8))
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(base)
    ctx.clip()
    let background = CGGradient(colorsSpace: space, colors: [rgb(0x3B82F6), rgb(0x6D3BEF), rgb(0x9B2FD6)] as CFArray, locations: [0, 0.55, 1])!
    ctx.drawLinearGradient(background, start: CGPoint(x: 160, y: 924), end: CGPoint(x: 864, y: 100), options: [])
    // Brilho suave no alto.
    let shine = CGGradient(colorsSpace: space, colors: [rgb(0xFFFFFF, 0.22), rgb(0xFFFFFF, 0)] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(shine, startCenter: CGPoint(x: 330, y: 860), startRadius: 0, endCenter: CGPoint(x: 330, y: 860), endRadius: 560, options: [])
    ctx.restoreGState()

    // Balão de trás: a fala original, mais apagada.
    ctx.addPath(bubble(CGRect(x: 196, y: 560, width: 470, height: 250), radius: 70, tail: -1))
    ctx.setFillColor(rgb(0xFFFFFF, 0.28))
    ctx.fillPath()
    ctx.setFillColor(rgb(0xFFFFFF, 0.55))
    for (y, w) in [(708.0, 300.0), (640.0, 210.0)] {
        ctx.addPath(CGPath(roundedRect: CGRect(x: 256, y: y, width: w, height: 34), cornerWidth: 17, cornerHeight: 17, transform: nil))
    }
    ctx.fillPath()

    // Balão da frente: a legenda traduzida.
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 30, color: rgb(0x1E0B5C, 0.45))
    ctx.addPath(bubble(CGRect(x: 330, y: 300, width: 520, height: 300), radius: 80, tail: 1))
    ctx.setFillColor(rgb(0xFFFFFF))
    ctx.fillPath()
    ctx.restoreGState()

    // Duas linhas de legenda, a de baixo em amarelo como legenda de filme.
    ctx.addPath(CGPath(roundedRect: CGRect(x: 400, y: 480, width: 380, height: 46), cornerWidth: 23, cornerHeight: 23, transform: nil))
    ctx.setFillColor(rgb(0x5B3BE0))
    ctx.fillPath()
    ctx.addPath(CGPath(roundedRect: CGRect(x: 400, y: 384, width: 270, height: 46), cornerWidth: 23, cornerHeight: 23, transform: nil))
    ctx.setFillColor(rgb(0xF5B400))
    ctx.fillPath()
}

let out = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let px = points * scale
        let ctx = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.scaleBy(x: CGFloat(px) / 1024, y: CGFloat(px) / 1024)
        draw(ctx)
        let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
        let dest = CGImageDestinationCreateWithURL(out.appendingPathComponent(name) as CFURL, UTType.png.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(dest, ctx.makeImage()!, nil)
        guard CGImageDestinationFinalize(dest) else { fatalError("não gravou \(name)") }
    }
}
