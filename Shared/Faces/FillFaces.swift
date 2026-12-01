import CoreText
import HoraCore
import SwiftUI
import WidgetKit

// Les styles plein cadre (troisième planche, `design/maquettes/propositions-3.html`) :
// Manifeste, Contour, Défonce, Débord, Mot à mot. La devise, ou le compte en lettres,
// remplit tout le widget ; le compte se pose par-dessus.

// MARK: - Lignes pleine largeur

/// Des lignes de même hauteur qui touchent chacune les deux bords.
///
/// Avec une police à axe de chasse (Archivo), la taille vient de la hauteur et la chasse varie,
/// de 62 à 125 %, pour atteindre la largeur. Sans cet axe, la taille seule s'ajuste.
struct FillLines: View {
    struct Outline {
        var stroke: Color
        var width: CGFloat
        var fill: Color
    }

    let lines: [String]
    let spec: TypeSpec
    var color: Color = .primary
    var outline: Outline? = nil

    var body: some View {
        GeometryReader { geo in
            let lineHeight = geo.size.height / CGFloat(max(lines.count, 1))
            VStack(spacing: 0) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    let fitted = FillLines.fit(line, spec: spec, width: geo.size.width, lineHeight: lineHeight)
                    lineView(line, fitted)
                        .frame(width: geo.size.width, height: lineHeight, alignment: .leading)
                }
            }
        }
    }

    @ViewBuilder
    private func lineView(_ line: String, _ fitted: Fitted) -> some View {
        let text = Text(fitted.spec.cased(line))
            .font(fitted.spec.font(fitted.size))
            .tracking(fitted.spec.tracking(fitted.size))
        Group {
            if let outline {
                // SwiftUI ne sait pas tracer le contour d'un texte : huit copies décalées dessinent
                // le trait, une neuvième, couleur de fond, évide la lettre.
                ZStack {
                    ForEach(0..<8, id: \.self) { i in
                        let angle = Double(i) * .pi / 4
                        text.foregroundStyle(outline.stroke)
                            .offset(x: cos(angle) * outline.width, y: sin(angle) * outline.width)
                    }
                    text.foregroundStyle(outline.fill)
                }
            } else {
                text.foregroundStyle(color)
            }
        }
        .lineLimit(1)
        .fixedSize()
        .offset(y: fitted.capCenterOffset)
    }

    struct Fitted {
        var spec: TypeSpec
        var size: CGFloat
        /// Décalage vertical qui centre les capitales (et non la boîte de ligne) dans la ligne.
        var capCenterOffset: CGFloat
    }

    private static let cacheLock = NSLock()
    nonisolated(unsafe) private static var cache: [String: Fitted] = [:]

    static func fit(_ text: String, spec: TypeSpec, width: CGFloat, lineHeight: CGFloat) -> Fitted {
        let key = "\(text)|\(spec.face.rawValue)|\(spec.weight ?? 0)|\(width.rounded())|\(lineHeight.rounded())"
        cacheLock.lock()
        if let hit = cache[key] { cacheLock.unlock(); return hit }
        cacheLock.unlock()

        var spec = spec
        var size = lineHeight / 0.82
        if spec.face.hasWidthAxis {
            spec.width = 125
            if HoraFonts.width(text, spec, size: size) > width {
                var low: CGFloat = 62, high: CGFloat = 125
                for _ in 0..<12 {
                    let mid = (low + high) / 2
                    spec.width = mid
                    if HoraFonts.width(text, spec, size: size) > width { high = mid } else { low = mid }
                }
                spec.width = low
            }
        }
        let measured = HoraFonts.width(text, spec, size: size)
        if measured > width { size *= width / measured }

        let font = HoraFonts.ctFont(spec, size: size)
        let ascent = CTFontGetAscent(font), descent = CTFontGetDescent(font), cap = CTFontGetCapHeight(font)
        let offset = (descent - ascent + cap) / 2
        let fitted = Fitted(spec: spec, size: size, capCenterOffset: offset)

        cacheLock.lock()
        if cache.count > 500 { cache.removeAll() }
        cache[key] = fitted
        cacheLock.unlock()
        return fitted
    }
}

extension FaceContext {
    /// La couleur du compte dans les styles plein cadre : l'accent, s'il est activé, va au nombre.
    var countColor: Color { colors.accentOn ? colors.accent : colors.ink }

    func count(_ string: String, _ spec: TypeSpec, _ size: CGFloat) -> some View {
        Text(spec.cased(string)).hora(spec, size * s).foregroundStyle(countColor)
    }

    func countSecondary(_ spec: TypeSpec, _ size: CGFloat, alignment: Alignment) -> some View {
        SecondaryView(line: content.secondary, spec: spec, size: size * s, alignment: alignment)
            .foregroundStyle(countColor)
    }

    func mottoLines(maxLines: Int) -> [String] {
        let lines = TextLayout.lines(content.motto, maxLines: maxLines)
        return lines.isEmpty ? [content.arrivalPhrase] : lines
    }
}

// MARK: - Manifeste : la devise ton sur ton, plein cadre

enum ManifesteFace {
    typealias B = StyleBook.Manifeste

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            ZStack(alignment: .bottomLeading) {
                FillLines(lines: ctx.mottoLines(maxLines: 4), spec: B.fill, color: ctx.colors.texture)
                VStack(alignment: .leading, spacing: 0) {
                    if ctx.c.hasArrived {
                        Text(B.number.cased(ctx.c.arrivalPhrase).hyphenatedInHalf)
                            .font(B.number.font(44 * ctx.s))
                            .lineSpacing(-8 * ctx.s)
                            .minimumScaleFactor(0.5)
                            .foregroundStyle(ctx.countColor)
                        ctx.count(ctx.c.arrivalDate, B.unit, 9).padding(.top, 4 * ctx.s)
                    } else {
                        if !ctx.c.unit.isEmpty { ctx.count(ctx.c.unit, B.unit, 9) }
                        ctx.count(ctx.c.primary, B.number, 78).widgetAccentable()
                        ctx.countSecondary(B.timer, 18, alignment: .leading).padding(.top, 4 * ctx.s)
                    }
                }
            }
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            ZStack(alignment: .bottom) {
                FillLines(lines: ctx.mottoLines(maxLines: 3), spec: B.fill, color: ctx.colors.texture)
                HStack(alignment: .bottom) {
                    if ctx.c.hasArrived {
                        ctx.count(ctx.c.arrivalPhrase, B.number, 70)
                        Spacer(minLength: 8)
                        ctx.count(ctx.c.arrivalDate, B.unit, 10)
                    } else {
                        ctx.count(ctx.c.primary, B.number, 110).widgetAccentable()
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: 2 * ctx.s) {
                            if !ctx.c.unit.isEmpty { ctx.count(ctx.c.unit, B.unit, 11) }
                            ctx.countSecondary(B.timer, 34, alignment: .trailing)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Contour : lettres évidées, compte plein

enum ContourFace {
    typealias B = StyleBook.Contour

    static func outline(_ ctx: FaceContext) -> FillLines.Outline {
        FillLines.Outline(stroke: ctx.colors.ink, width: 0.8 * ctx.s, fill: ctx.colors.background)
    }

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            ZStack {
                FillLines(lines: ctx.mottoLines(maxLines: 4), spec: B.fill, outline: ContourFace.outline(ctx))
                VStack(spacing: 4 * ctx.s) {
                    if ctx.c.hasArrived {
                        Text(B.number.cased(ctx.c.arrivalPhrase).hyphenatedInHalf)
                            .font(B.number.font(22 * ctx.s))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(ctx.countColor)
                    } else {
                        ctx.count(ctx.c.primary, B.number, 52).widgetAccentable()
                        ctx.countSecondary(B.timer, 12, alignment: .center)
                    }
                }
            }
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            ZStack {
                FillLines(lines: ctx.mottoLines(maxLines: 3), spec: B.fill, outline: ContourFace.outline(ctx))
                HStack(alignment: .lastTextBaseline, spacing: 16 * ctx.s) {
                    if ctx.c.hasArrived {
                        ctx.count(ctx.c.arrivalPhrase, B.number, 38)
                    } else {
                        ctx.count(ctx.c.primary, B.number, 84).widgetAccentable()
                        ctx.countSecondary(B.timer, 20, alignment: .leading)
                    }
                }
            }
        }
    }
}

// MARK: - Défonce : le compte découpé dans la devise

enum DefonceFace {
    typealias B = StyleBook.Defonce

    /// Le compte en deux couches : encre partout, puis couleur de fond là où il croise les lettres.
    /// Pas de mode de fusion : le résultat est exact avec toutes les palettes.
    struct Knockout<Count: View>: View {
        let ctx: FaceContext
        let lines: [String]
        @ViewBuilder let count: () -> Count

        var body: some View {
            ZStack {
                FillLines(lines: lines, spec: B.fill, color: ctx.colors.ink)
                count()
                    .foregroundStyle(ctx.countColor)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                count()
                    .foregroundStyle(ctx.colors.background)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .mask { FillLines(lines: lines, spec: B.fill, color: .black) }
            }
        }
    }

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            Knockout(ctx: ctx, lines: ctx.mottoLines(maxLines: 4)) {
                VStack(spacing: 0) {
                    if ctx.c.hasArrived {
                        Text(B.number.cased(ctx.c.arrivalPhrase)).hora(B.number, 62 * ctx.s)
                    } else {
                        Text(ctx.c.primary).hora(B.number, 96 * ctx.s).widgetAccentable()
                        SecondaryView(line: ctx.c.secondary, spec: B.timer, size: 22 * ctx.s, alignment: .center)
                    }
                }
            }
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            Knockout(ctx: ctx, lines: ctx.mottoLines(maxLines: 3)) {
                HStack(alignment: .lastTextBaseline, spacing: 18 * ctx.s) {
                    if ctx.c.hasArrived {
                        Text(B.number.cased(ctx.c.arrivalPhrase)).hora(B.number, 110 * ctx.s)
                    } else {
                        Text(ctx.c.primary).hora(B.number, 130 * ctx.s).widgetAccentable()
                        SecondaryView(line: ctx.c.secondary, spec: B.timer, size: 38 * ctx.s, alignment: .leading)
                    }
                }
            }
        }
    }
}

// MARK: - Débord : le nombre plus large que le widget

/// Les marges qui séparent la face du bord du widget : le Débord s'en sert pour déborder.
struct FaceOuterMarginsKey: EnvironmentKey {
    static let defaultValue = EdgeInsets()
}

extension EnvironmentValues {
    var faceOuterMargins: EdgeInsets {
        get { self[FaceOuterMarginsKey.self] }
        set { self[FaceOuterMarginsKey.self] = newValue }
    }
}

enum DebordFace {
    typealias B = StyleBook.Debord

    struct Composition: View {
        let ctx: FaceContext
        let mottoSize: CGFloat
        let timerSize: CGFloat
        @Environment(\.faceOuterMargins) private var margins

        var body: some View {
            ZStack(alignment: .top) {
                GeometryReader { geo in
                    let text = ctx.c.hasArrived ? ctx.c.arrivalPhrase : ctx.c.primary
                    let width = geo.size.width
                    // Le nombre prend toute la largeur (avec 4 % de débord) ; son pied est coupé.
                    let size = 100 * (width * 1.04) / max(HoraFonts.width(text, B.number, size: 100), 1)
                    let font = HoraFonts.ctFont(B.number, size: size)
                    Text(text)
                        .font(Font(font))
                        .tracking(B.number.tracking(size))
                        .foregroundStyle(ctx.countColor)
                        .lineLimit(1)
                        .fixedSize()
                        .widgetAccentable()
                        .frame(width: width, height: geo.size.height, alignment: .bottomLeading)
                        .offset(x: -width * 0.03, y: CTFontGetDescent(font) + size * 0.14)
                }
                .padding(EdgeInsets(top: -margins.top, leading: -margins.leading,
                                    bottom: -margins.bottom, trailing: -margins.trailing))

                HStack(alignment: .firstTextBaseline) {
                    ctx.motto(B.motto, mottoSize).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalDate, B.timer, timerSize * 0.9)
                    } else {
                        ctx.secondary(B.timer, timerSize, alignment: .trailing)
                    }
                }
            }
        }
    }

    struct Square: View {
        let ctx: FaceContext
        var body: some View { Composition(ctx: ctx, mottoSize: 7, timerSize: 12) }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View { Composition(ctx: ctx, mottoSize: 8, timerSize: 16) }
    }
}

// MARK: - Mot à mot : le compte en toutes lettres, plein cadre

enum MotAMotFace {
    typealias B = StyleBook.MotAMot

    struct Composition: View {
        let ctx: FaceContext
        let maxLines: Int
        let topSize: CGFloat

        var body: some View {
            VStack(spacing: 6 * ctx.s) {
                HStack(alignment: .firstTextBaseline) {
                    Text(B.top.cased(ctx.c.motto)).hora(B.top, topSize * ctx.s).foregroundStyle(ctx.colors.accent)
                    Spacer(minLength: 8)
                    if ctx.c.hasArrived {
                        Text(B.top.cased(ctx.c.arrivalDate)).hora(B.top, topSize * ctx.s).foregroundStyle(ctx.colors.accent)
                    } else {
                        SecondaryView(line: ctx.c.secondary, spec: B.top, size: topSize * 1.25 * ctx.s, alignment: .trailing)
                            .foregroundStyle(ctx.colors.accent)
                    }
                }
                FillLines(lines: TextLayout.lines(ctx.c.hasArrived ? ctx.c.arrivalPhrase : ctx.c.primary, maxLines: maxLines),
                          spec: B.fill, color: ctx.countColor)
                    .widgetAccentable()
            }
        }
    }

    struct Square: View {
        let ctx: FaceContext
        var body: some View { Composition(ctx: ctx, maxLines: 4, topSize: 7) }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View { Composition(ctx: ctx, maxLines: 2, topSize: 8) }
    }
}

// MARK: - Écran verrouillé

/// Les styles plein cadre sur l'écran verrouillé : une seule couleur imposée par le système,
/// la devise en transparence, le compte en plein.
struct FillRectangular: View {
    let ctx: FaceContext

    private var specs: (fill: TypeSpec, number: TypeSpec, timer: TypeSpec) {
        switch ctx.c.style {
        case .contour: (StyleBook.Contour.fill, StyleBook.Contour.number, StyleBook.Contour.timer)
        case .defonce: (StyleBook.Defonce.fill, StyleBook.Defonce.number, StyleBook.Defonce.timer)
        case .debord: (StyleBook.Debord.motto, StyleBook.Debord.number, StyleBook.Debord.timer)
        default: (StyleBook.Manifeste.fill, StyleBook.Manifeste.number, StyleBook.Manifeste.timer)
        }
    }

    var body: some View {
        let fill = specs.fill
        let number = specs.number
        let timer = specs.timer
        let isWords = ctx.c.style == .motamot
        VStack(alignment: .leading, spacing: 0) {
            FillLines(lines: [isWords ? ctx.c.motto : (ctx.hasMotto ? ctx.c.motto : " ")], spec: fill,
                      color: ctx.colors.ink.opacity(isWords ? 0.8 : 0.35))
                .frame(height: isWords ? 10 : 18)
            if ctx.c.hasArrived {
                Text(number.cased(ctx.c.arrivalPhrase)).hora(number, 30).foregroundStyle(ctx.colors.ink)
            } else if isWords {
                FillLines(lines: [ctx.c.primary], spec: StyleBook.MotAMot.fill, color: ctx.colors.ink)
            } else {
                HStack(alignment: .lastTextBaseline) {
                    Text(ctx.c.primary).hora(number, 44).foregroundStyle(ctx.colors.ink).widgetAccentable()
                    Spacer(minLength: 4)
                    SecondaryView(line: ctx.c.secondary, spec: timer, size: 20, alignment: .trailing)
                        .foregroundStyle(ctx.colors.ink)
                }
            }
        }
    }
}
