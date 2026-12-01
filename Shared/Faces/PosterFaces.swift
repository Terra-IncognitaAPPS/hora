import HoraCore
import SwiftUI
import WidgetKit

// Les trois styles de la deuxième planche (Affiche, Signalétique, Large), d'après
// `design/maquettes/propositions-2.html`. Tailles du petit widget ; `ctx.s` les met à l'échelle.

// MARK: - Affiche : extra-condensé, la devise à la verticale

enum AfficheFace {
    typealias B = StyleBook.Affiche

    /// Largeur réservée à la devise verticale, le long du bord droit.
    static func gutter(_ s: CGFloat) -> CGFloat { 18 * s }

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalDate, B.date, 9)
                    Spacer(minLength: 0)
                    Text(B.cased(ctx.c.arrivalPhrase).hyphenatedInHalf)
                        .font(B.arrival.font(40 * ctx.s))
                        .lineSpacing(-6 * ctx.s)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(ctx.colors.ink)
                } else {
                    if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 9) }
                    ctx.secondary(B.timer, 22, alignment: .leading)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.primary, B.number, 104)
                        .padding(.leading, -4 * ctx.s)
                        .widgetAccentable()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .padding(.trailing, AfficheFace.gutter(ctx.s))
            .overlay { VerticalMotto(ctx: ctx, spec: B.motto, size: 7.5) }
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            Group {
                if ctx.c.hasArrived {
                    VStack(alignment: .leading, spacing: 0) {
                        ctx.text(ctx.c.arrivalDate, B.date, 10)
                        Spacer(minLength: 0)
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 60)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                } else {
                    HStack(alignment: .bottom, spacing: 8 * ctx.s) {
                        ctx.text(ctx.c.primary, B.number, 150)
                            .padding(.leading, -5 * ctx.s)
                            .widgetAccentable()
                        Spacer(minLength: 0)
                        VStack(alignment: .trailing, spacing: 4 * ctx.s) {
                            if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 11) }
                            ctx.secondary(B.timer, 46, alignment: .trailing)
                        }
                        .padding(.bottom, 4 * ctx.s)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                }
            }
            .padding(.trailing, AfficheFace.gutter(ctx.s) + 2 * ctx.s)
            .overlay { VerticalMotto(ctx: ctx, spec: B.motto, size: 7.5) }
        }
    }

    struct Rectangular: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                if ctx.hasMotto { ctx.text(ctx.c.motto, B.unit, 9).opacity(0.8) }
                HStack(alignment: .firstTextBaseline) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 34)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 44).widgetAccentable()
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 22, alignment: .trailing)
                    }
                }
            }
        }
    }
}

/// La devise couchée à la verticale le long du bord droit, lue de haut en bas.
struct VerticalMotto: View {
    let ctx: FaceContext
    let spec: TypeSpec
    let size: CGFloat

    var body: some View {
        if ctx.hasMotto {
            GeometryReader { geo in
                let line = size * ctx.s * 1.3
                Text(spec.cased(ctx.c.motto))
                    .font(spec.font(size * ctx.s))
                    .tracking(spec.tracking(size * ctx.s))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(ctx.colors.motto)
                    .frame(width: geo.size.height, height: line, alignment: .leading)
                    .rotationEffect(.degrees(90))
                    .position(x: geo.size.width - line / 2, y: geo.size.height / 2)
            }
        }
    }
}

// MARK: - Signalétique : capitales condensées, filet épais

enum SignalFace {
    typealias B = StyleBook.Signal

    /// L'en-tête : la devise et le filet de 3 pt.
    struct Header: View {
        let ctx: FaceContext
        var size: CGFloat = 15
        var body: some View {
            VStack(alignment: .leading, spacing: 7 * ctx.s) {
                ctx.text(ctx.hasMotto ? ctx.c.motto : " ", B.motto, size)
                Rectangle().fill(ctx.colors.ink).frame(height: 3 * ctx.s)
            }
        }
    }

    /// L'unité posée à la verticale contre le nombre, lue de bas en haut.
    struct SideUnit: View {
        let ctx: FaceContext
        let size: CGFloat
        var body: some View {
            let length = 60 * ctx.s
            ctx.text(ctx.c.unit, B.unit, size)
                .frame(width: length, height: size * ctx.s * 1.2, alignment: .leading)
                .rotationEffect(.degrees(-90))
                .frame(width: size * ctx.s * 1.2, height: length)
        }
    }

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Header(ctx: ctx)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 54)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.arrivalDate, B.date, 20)
                } else {
                    HStack(alignment: .bottom, spacing: 6 * ctx.s) {
                        ctx.text(ctx.c.primary, B.number, 86).widgetAccentable()
                        if !ctx.c.unit.isEmpty { SideUnit(ctx: ctx, size: 13).padding(.bottom, 9 * ctx.s) }
                    }
                    Spacer(minLength: 0)
                    ctx.secondary(B.timer, 26, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Header(ctx: ctx)
                Spacer(minLength: 0)
                HStack(alignment: .lastTextBaseline, spacing: 10 * ctx.s) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 80)
                        Spacer(minLength: 8)
                        ctx.text(ctx.c.arrivalDateWithTime, B.date, 20)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 104).widgetAccentable()
                        if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 16) }
                        Spacer(minLength: 8)
                        ctx.secondary(B.timer, 44, alignment: .trailing)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    struct Rectangular: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                if ctx.hasMotto { ctx.motto(B.motto, 13) }
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 40)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 42).widgetAccentable()
                        ctx.text(ctx.c.unit, B.unit, 13)
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 24, alignment: .trailing)
                    }
                }
            }
        }
    }
}

// MARK: - Large : grotesque très large, tout en bas de casse

enum LargeFace {
    typealias B = StyleBook.Large

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ctx.motto(B.motto, 8).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    Text(B.cased(ctx.c.arrivalPhrase).hyphenatedInHalf)
                        .font(B.arrival.font(30 * ctx.s))
                        .tracking(B.arrival.tracking(30 * ctx.s))
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(ctx.colors.ink)
                    ctx.text(ctx.c.arrivalDate, B.date, 10).padding(.top, 6 * ctx.s)
                } else {
                    ctx.text(ctx.c.primary, B.number, 60)
                        .padding(.leading, -3 * ctx.s)
                        .padding(.bottom, 8 * ctx.s)
                        .widgetAccentable()
                    HStack(alignment: .firstTextBaseline) {
                        ctx.text(ctx.c.unit, B.unit, 11)
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 13, alignment: .trailing)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ctx.motto(B.motto, 8).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                HStack(alignment: .bottom) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 38)
                        Spacer(minLength: 8)
                        ctx.text(ctx.c.arrivalDate, B.date, 10)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 92)
                            .padding(.leading, -5 * ctx.s)
                            .widgetAccentable()
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: 4 * ctx.s) {
                            if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 12) }
                            ctx.secondary(B.timer, 22, alignment: .trailing)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    struct Rectangular: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 2) {
                if ctx.hasMotto { ctx.motto(B.motto, 8) }
                HStack(alignment: .firstTextBaseline) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 24)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 32).widgetAccentable()
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 15, alignment: .trailing)
                    }
                }
            }
        }
    }
}

// MARK: - Outils

private extension StyleBook.Affiche {
    static func cased(_ text: String) -> String { arrival.cased(text) }
}

private extension StyleBook.Large {
    static func cased(_ text: String) -> String { arrival.cased(text) }
}

extension String {
    /// Coupe un mot long en deux lignes, avec un trait d'union : « MAINTENANT » → « MAIN- / TENANT ».
    var hyphenatedInHalf: String {
        guard count > 8, !contains(" ") else { return self }
        let trimmed = hasSuffix(".") ? String(dropLast()) : self
        let suffix = hasSuffix(".") ? "." : ""
        let half = trimmed.index(trimmed.startIndex, offsetBy: trimmed.count / 2 - 1)
        return "\(trimmed[..<half])-\n\(trimmed[half...])\(suffix)"
    }
}
