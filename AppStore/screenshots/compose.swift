import AppKit

// 앱스토어 스크린샷 합성기 — 앱 창 캡처에 설명 문구를 얹어 2880×1800(16:10) PNG 를 만든다.
//
//   swift AppStore/screenshots/compose.swift <출력 폴더>
//
// 원본 창 캡처는 AppStore/screenshots/raw/ 에 있다(스토어판 빌드를 밝은 모드로 띄워
// `screencapture -o -l<창 ID>` 로 찍은 것, 2배율).

let W = 2880, H = 1800
let here = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let outDir = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : here.path)

let ink = NSColor(srgbRed: 0.11, green: 0.11, blue: 0.13, alpha: 1)
let sub = NSColor(srgbRed: 0.36, green: 0.38, blue: 0.43, alpha: 1)
let accent = NSColor(srgbRed: 0.10, green: 0.45, blue: 0.91, alpha: 1)
let bad = NSColor(srgbRed: 0.78, green: 0.25, blue: 0.22, alpha: 1)
let good = NSColor(srgbRed: 0.13, green: 0.55, blue: 0.30, alpha: 1)

func text(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, at p: NSPoint, lineHeight: CGFloat? = nil, strike: Bool = false) {
    let para = NSMutableParagraphStyle()
    if let lh = lineHeight { para.minimumLineHeight = lh; para.maximumLineHeight = lh }
    var attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight), .foregroundColor: color, .paragraphStyle: para]
    if strike { attrs[.strikethroughStyle] = NSUnderlineStyle.single.rawValue; attrs[.strikethroughColor] = color }
    let a = NSAttributedString(string: s, attributes: attrs)
    let r = a.boundingRect(with: NSSize(width: 1500, height: 2000), options: [.usesLineFragmentOrigin])
    a.draw(with: NSRect(x: p.x, y: p.y - r.height, width: 1500, height: r.height), options: [.usesLineFragmentOrigin])
}

/// (title 은 왼쪽 큰 글씨, body 는 그 아래 그리기 클로저)
func render(_ name: String, window: String, title: String, subtitle: String, extra: ((CGFloat) -> Void)? = nil) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: W, height: H)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    // 배경
    NSGradient(colors: [NSColor(srgbRed: 0.96, green: 0.95, blue: 0.92, alpha: 1),
                        NSColor(srgbRed: 0.89, green: 0.93, blue: 0.98, alpha: 1)])!
        .draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: -35)

    // 앱 창 (오른쪽)
    let img = NSImage(contentsOf: here.appendingPathComponent("raw/\(window)"))!
    let srcRep = img.representations[0]
    let pw = CGFloat(srcRep.pixelsWide), ph = CGFloat(srcRep.pixelsHigh)
    let scale = min(1560 / ph, 1.2)
    let dw = pw * scale, dh = ph * scale
    let rect = NSRect(x: CGFloat(W) - dw - 330, y: (CGFloat(H) - dh) / 2, width: dw, height: dh)
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.28); shadow.shadowBlurRadius = 70; shadow.shadowOffset = NSSize(width: 0, height: -26)
    NSGraphicsContext.saveGraphicsState()
    shadow.set()
    let clip = NSBezierPath(roundedRect: rect, xRadius: 24 * scale, yRadius: 24 * scale)
    NSColor.white.setFill(); clip.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.saveGraphicsState()
    clip.addClip()
    NSGraphicsContext.current?.imageInterpolation = .high
    img.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()

    // 문구 (왼쪽)
    let left: CGFloat = 230
    text("한글모아", size: 54, weight: .semibold, color: accent, at: NSPoint(x: left, y: 1330))
    text(title, size: 128, weight: .bold, color: ink, at: NSPoint(x: left, y: 1230), lineHeight: 164)
    let titleLines = CGFloat(title.split(separator: "\n").count)
    let subY = 1230 - titleLines * 164 - 50
    text(subtitle, size: 58, weight: .regular, color: sub, at: NSPoint(x: left, y: subY), lineHeight: 88)
    let subLines = CGFloat(subtitle.split(separator: "\n").count)
    extra?(subY - subLines * 88 - 90)

    NSGraphicsContext.restoreGraphicsState()
    // 앱스토어는 투명도(알파 채널)가 있는 스크린샷을 거부한다 → 알파 없는 비트맵으로 옮겨 저장.
    let opaque = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                           space: CGColorSpace(name: CGColorSpace.sRGB)!,
                           bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    opaque.draw(rep.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
    let url = outDir.appendingPathComponent(name)
    try! NSBitmapImageRep(cgImage: opaque.makeImage()!).representation(using: .png, properties: [:])!.write(to: url)
    print("wrote \(url.lastPathComponent) \(rep.pixelsWide)×\(rep.pixelsHigh)")
}

try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

// 1. 무엇을 하는 앱인가 — 풀어진 이름 → 멀쩡한 이름
render("1-한글이름.png", window: "window-ok.png",
       title: "맥 한글 파일명,\n윈도우에서도\n멀쩡하게",
       subtitle: "파일이나 폴더를 끌어다 놓으면 끝") { y in
    let left: CGFloat = 230
    let card = NSBezierPath(roundedRect: NSRect(x: left, y: y - 290, width: 1180, height: 290), xRadius: 36, yRadius: 36)
    NSColor.white.withAlphaComponent(0.78).setFill(); card.fill()
    text("윈도우에서 보면", size: 36, weight: .medium, color: sub, at: NSPoint(x: left + 56, y: y - 34))
    text("ㅎㅏㄴㄱㅡㄹ ㅂㅗㄱㅗㅅㅓ.hwp", size: 56, weight: .medium, color: bad, at: NSPoint(x: left + 56, y: y - 92), strike: true)
    text("→  한글 보고서.hwp", size: 64, weight: .bold, color: good, at: NSPoint(x: left + 56, y: y - 180))
}

// 2. zip 안의 이름까지
render("2-zip.png", window: "window-ok.png",
       title: "zip 안에 든\n이름까지",
       subtitle: "압축을 풀지 않고 고칩니다.\n비밀번호가 걸린 zip도 됩니다.") { y in
    let left: CGFloat = 230
    for (i, line) in ["내용물은 그대로, 이름만 고칩니다", "윈도우에서 쓸모없는 __MACOSX 폴더도 정리", "이미 정상인 zip은 건드리지 않습니다"].enumerated() {
        let yy = y - CGFloat(i) * 96
        text("✓", size: 54, weight: .bold, color: good, at: NSPoint(x: left, y: yy))
        text(line, size: 50, weight: .medium, color: ink, at: NSPoint(x: left + 80, y: yy - 2))
    }
}

// 3. 폴더를 지정해 두면 알아서, 안 된 것은 알려 준다
render("3-감시폴더.png", window: "window-warn.png",
       title: "폴더에 넣어 두면\n알아서 처리",
       subtitle: "고치지 못한 파일이 있으면\n먼저 알려 줍니다.") { y in
    let left: CGFloat = 230
    for (i, line) in ["메뉴바 아이콘이 그대로면 전부 처리된 것", "인터넷에 접속하지 않습니다", "지정한 폴더에만 접근합니다"].enumerated() {
        let yy = y - CGFloat(i) * 96
        text("✓", size: 54, weight: .bold, color: good, at: NSPoint(x: left, y: yy))
        text(line, size: 50, weight: .medium, color: ink, at: NSPoint(x: left + 80, y: yy - 2))
    }
}
