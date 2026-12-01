import HoraCore
import SwiftUI
import WidgetKit

// Les mises en page des quatre styles, d'après les maquettes validées.
// Tailles en points pour le petit widget (contenu de 138 pt de haut) ; `ctx.s` les met à l'échelle.

// MARK: - Didone : centré, chiffres monumentaux

enum DidoneFace {
    typealias B = StyleBook.Didone

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(spacing: 0) {
                ctx.motto(B.motto, 7.5).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    Text(ctx.c.arrivalPhrase.replacingFirstSpaceWithNewline)
                        .font(B.arrival.font(24 * ctx.s))
                        .multilineTextAlignment(.center)
                        .lineSpacing(-2 * ctx.s)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(ctx.colors.ink)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.arrivalDate, B.date, 8)
                } else {
                    ctx.text(ctx.c.primary, B.number, 66).widgetAccentable()
                    if !ctx.c.unit.isEmpty {
                        ctx.text(ctx.c.unit, B.unit, 13).padding(.top, -2 * ctx.s)
                    }
                    Spacer(minLength: 0)
                    ctx.secondary(B.timer, 14, alignment: .center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            VStack(spacing: 0) {
                ctx.motto(B.motto, 8).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 38)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.arrivalDateWithTime, B.date, 8)
                } else {
                    HStack(alignment: .center, spacing: 22 * ctx.s) {
                        ctx.text(ctx.c.primary, B.number, 100).widgetAccentable()
                        if !ctx.c.unit.isEmpty || ctx.c.secondary != .none {
                            VStack(alignment: .leading, spacing: 4 * ctx.s) {
                                if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 20) }
                                ctx.secondary(B.timer, 22, alignment: .leading)
                            }
                            .padding(.leading, 22 * ctx.s)
                            // Filet typographique de 0,5 pt, à la hauteur du bloc.
                            .overlay(alignment: .leading) {
                                Rectangle().fill(ctx.colors.ink).frame(width: 0.5)
                            }
                        }
                    }
                    Spacer(minLength: 0)
                    Color.clear.frame(height: 8 * ctx.s)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    struct Rectangular: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 2) {
                if ctx.hasMotto { ctx.motto(B.motto, 8) }
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 22)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        ctx.text(ctx.c.primary, B.number, 34).widgetAccentable()
                        ctx.text(ctx.c.unit, B.unit, 13)
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 16, alignment: .trailing)
                    }
                }
            }
        }
    }
}

// MARK: - Grotesque : ferré à gauche, le nombre tombe en bas

enum GrotesqueFace {
    typealias B = StyleBook.Grotesque

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ctx.motto(B.motto, 7.5).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 26)
                    ctx.text(ctx.c.arrivalDateWithTime, B.date, 11).padding(.top, 6 * ctx.s)
                } else {
                    ctx.text(ctx.c.primary, B.number, 72)
                        .padding(.leading, -3 * ctx.s)
                        .widgetAccentable()
                    HStack(alignment: .firstTextBaseline) {
                        ctx.text(ctx.c.unit, B.unit, 11)
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 15, alignment: .trailing)
                    }
                    .padding(.top, 4 * ctx.s)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ctx.motto(B.motto, 7.5).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    HStack(alignment: .lastTextBaseline) {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 44)
                        Spacer(minLength: 8)
                        ctx.text(ctx.c.arrivalDateWithTime, B.date, 11)
                    }
                } else {
                    HStack(alignment: .lastTextBaseline) {
                        ctx.text(ctx.c.primary, B.number, 104)
                            .padding(.leading, -5 * ctx.s)
                            .widgetAccentable()
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: 2 * ctx.s) {
                            ctx.text(ctx.c.unit, B.unit, 12)
                            ctx.secondary(B.timer, 32, alignment: .trailing)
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
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 24)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        ctx.text(ctx.c.primary, B.number, 36).widgetAccentable()
                        ctx.text(ctx.c.unit, B.unit, 12)
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 17, alignment: .trailing)
                    }
                }
            }
        }
    }
}

// MARK: - Machine : chasse fixe, compte en J−

enum MachineFace {
    typealias B = StyleBook.Machine

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                ctx.motto(B.motto, 8).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 44)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.arrivalDateWithTime, B.date, 10)
                } else {
                    ctx.text(ctx.c.primary, B.number, 44).widgetAccentable()
                    if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 9) }
                    Spacer(minLength: 0)
                    ctx.secondary(B.timer, 22, alignment: .leading)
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
                HStack(alignment: .firstTextBaseline) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.arrival, 60)
                        Spacer(minLength: 8)
                        ctx.text(ctx.c.arrivalDateWithTime, B.date, 10)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 60).widgetAccentable()
                        if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 12) }
                        Spacer(minLength: 8)
                        ctx.secondary(B.timer, 30, alignment: .trailing)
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
                if ctx.hasMotto { ctx.motto(B.motto, 8.5) }
                HStack(alignment: .firstTextBaseline) {
                    if ctx.c.hasArrived {
                        ctx.text(ctx.c.arrivalPhrase, B.number, 27)
                        Spacer(minLength: 4)
                        ctx.text(ctx.c.arrivalDateWithTime, B.date, 11)
                    } else {
                        ctx.text(ctx.c.primary, B.number, 27).widgetAccentable()
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 17, alignment: .trailing)
                    }
                }
            }
        }
    }
}

// MARK: - Éditorial : page de titre, elzéviriens

enum EditorialFace {
    typealias B = StyleBook.Editorial

    struct Square: View {
        let ctx: FaceContext
        var body: some View {
            VStack(spacing: 0) {
                ctx.motto(B.motto, 13).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 24)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.arrivalDate, B.date, 12)
                } else {
                    ctx.text(ctx.c.primary, B.number, 68).widgetAccentable()
                    if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 12) }
                    Spacer(minLength: 0)
                    ctx.secondary(B.timer, 15, alignment: .center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    struct Wide: View {
        let ctx: FaceContext
        var body: some View {
            VStack(spacing: 0) {
                ctx.motto(B.motto, 15).opacity(ctx.hasMotto ? 1 : 0)
                Spacer(minLength: 0)
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 34)
                    Spacer(minLength: 0)
                    ctx.text(ctx.c.arrivalDateWithTime, B.date, 12)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 12 * ctx.s) {
                        ctx.text(ctx.c.primary, B.number, 84).widgetAccentable()
                        if !ctx.c.unit.isEmpty { ctx.text(ctx.c.unit, B.unit, 18) }
                    }
                    Spacer(minLength: 0)
                    ctx.secondary(B.timer, 17, alignment: .center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    struct Rectangular: View {
        let ctx: FaceContext
        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                if ctx.hasMotto { ctx.motto(B.motto, 12) }
                if ctx.c.hasArrived {
                    ctx.text(ctx.c.arrivalPhrase, B.arrival, 22)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        ctx.text(ctx.c.primary, B.number, 34).widgetAccentable()
                        ctx.text(ctx.c.unit, B.unit, 13)
                        Spacer(minLength: 4)
                        ctx.secondary(B.timer, 17, alignment: .trailing)
                    }
                }
            }
        }
    }
}

private extension String {
    /// « C'est maintenant. » → « C'est⏎maintenant. »
    var replacingFirstSpaceWithNewline: String {
        guard let range = range(of: " ") else { return self }
        return replacingCharacters(in: range, with: "\n")
    }
}
