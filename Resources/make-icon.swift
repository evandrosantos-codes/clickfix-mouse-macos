// Desenha o ícone do app: um mouse com fio e o lado direito destacado.
// Uso: make-icon <pasta.iconset>
import AppKit

func rgb(_ hex: Int) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: 1)
}

func draw(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let unit = CGFloat(px) / 1024
    let scale = NSAffineTransform()
    scale.scale(by: unit)
    scale.concat()

    let small = px <= 64
    let seam: CGFloat = small ? 36 : 16

    // Fundo
    let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824),
                            xRadius: 185, yRadius: 185)
    NSGradient(starting: rgb(0x3E6FB5), ending: rgb(0x1B3766))!.draw(in: tile, angle: -90)
    tile.addClip()

    // Fio, saindo pelo alto
    let cable = NSBezierPath()
    cable.move(to: NSPoint(x: 512, y: 780))
    cable.line(to: NSPoint(x: 512, y: 940))
    cable.lineWidth = small ? 48 : 30
    rgb(0xDCE4EF).setStroke()
    cable.stroke()

    // Corpo
    let frame = NSRect(x: 307, y: 180, width: 410, height: 630)
    let body = NSBezierPath(roundedRect: frame, xRadius: 205, yRadius: 205)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()  // a sombra ignora a escala do contexto
    shadow.shadowColor = NSColor(white: 0, alpha: 0.35)
    shadow.shadowBlurRadius = 45 * unit
    shadow.shadowOffset = NSSize(width: 0, height: -18 * unit)
    shadow.set()
    NSColor.white.setFill()
    body.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(starting: rgb(0xFFFFFF), ending: rgb(0xDDE3EC))!.draw(in: body, angle: -90)

    // Lado direito destacado e vincos entre os botões
    let split: CGFloat = 500
    NSGraphicsContext.saveGraphicsState()
    body.addClip()
    NSGradient(starting: rgb(0xFFA52E), ending: rgb(0xF56A0A))!
        .draw(in: NSRect(x: 512, y: split, width: 205, height: 310), angle: -90)
    rgb(0x24467D).setFill()
    NSRect(x: 512 - seam / 2, y: split, width: seam, height: 310).fill()
    NSRect(x: 307, y: split - seam / 2, width: 410, height: seam).fill()
    NSGraphicsContext.restoreGraphicsState()

    // Bolinha de rolagem: só onde há pixels para ela
    if !small {
        rgb(0x24467D).setFill()
        NSBezierPath(ovalIn: NSRect(x: 466, y: 624, width: 92, height: 92)).fill()
        rgb(0xEEF2F7).setFill()
        NSBezierPath(ovalIn: NSRect(x: 482, y: 640, width: 60, height: 60)).fill()
    }
    NSGraphicsContext.current?.flushGraphics()
    return rep.representation(using: .png, properties: [:])!
}

let out = URL(fileURLWithPath: CommandLine.arguments[1])
for size in [16, 32, 128, 256, 512] {
    try draw(size).write(to: out.appendingPathComponent("icon_\(size)x\(size).png"))
    try draw(size * 2).write(to: out.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
