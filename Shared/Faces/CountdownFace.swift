import HoraCore
import SwiftUI
import WidgetKit

/// Où une face est affichée.
enum FaceFamily: String, CaseIterable, Identifiable {
    case small, medium, large, extraLarge
    case rectangular, circular, inline
    /// Pendule et affiche : la face remplit l'espace, en carré ou en large selon la géométrie.
    case fill

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: "Petit"
        case .medium: "Moyen"
        case .large: "Grand"
        case .extraLarge: "Très grand"
        case .rectangular: "Verrouillé, rectangulaire"
        case .circular: "Verrouillé, circulaire"
        case .inline: "Verrouillé, en ligne"
        case .fill: "Plein écran"
        }
    }

    /// Taille en points (iPhone 6,7″), pour les épreuves de l'atelier.
    var proofSize: CGSize {
        switch self {
        case .small: CGSize(width: 170, height: 170)
        case .medium: CGSize(width: 364, height: 170)
        case .large: CGSize(width: 364, height: 382)
        case .extraLarge: CGSize(width: 715, height: 334)
        case .rectangular: CGSize(width: 172, height: 76)
        case .circular: CGSize(width: 76, height: 76)
        case .inline: CGSize(width: 240, height: 22)
        case .fill: CGSize(width: 430, height: 932)
        }
    }

    var isAccessory: Bool { self == .rectangular || self == .circular || self == .inline }

    init(_ family: WidgetFamily) {
        switch family {
        case .systemSmall: self = .small
        case .systemMedium: self = .medium
        case .systemLarge: self = .large
        case .systemExtraLarge: self = .extraLarge
        #if os(iOS)
        case .accessoryRectangular: self = .rectangular
        case .accessoryCircular: self = .circular
        case .accessoryInline: self = .inline
        #endif
        default: self = .small
        }
    }
}

/// Mise en page de base : carrée (petit, grand, pendule en portrait) ou large (moyen, très grand).
enum FaceLayout {
    case square, wide

    /// Hauteur de référence du contenu (petit et moyen widgets, marges déduites).
    static let referenceHeight: CGFloat = 138
    static let referenceWideWidth: CGFloat = 332

    static func resolve(_ family: FaceFamily, size: CGSize) -> (FaceLayout, CGFloat) {
        switch family {
        case .medium, .extraLarge:
            return (.wide, min(size.height / referenceHeight, size.width / referenceWideWidth))
        case .fill where size.width > size.height * 1.4:
            return (.wide, min(size.height / referenceHeight, size.width / referenceWideWidth))
        default:
            return (.square, min(size.width, size.height) / referenceHeight)
        }
    }
}

/// La face d'un compteur : la seule vue de rendu d'Hora, partagée par les widgets, l'atelier,
/// la liste, la pendule et l'affiche. Elle ne dessine ni fond ni marges : le conteneur s'en charge.
struct CountdownFace: View {
    let content: FaceContent
    let family: FaceFamily
    let colors: FaceColors
    /// Vrai dans un widget : le fond circulaire vient alors du système.
    var inWidget = false

    var body: some View {
        switch family {
        case .inline:
            Text(content.sentence)
        case .rectangular:
            accessoryRectangular
        case .circular:
            accessoryCircular
        default:
            GeometryReader { geo in
                let (layout, s) = FaceLayout.resolve(family, size: geo.size)
                styled(layout: layout, s: s)
                    .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }

    @ViewBuilder
    private func styled(layout: FaceLayout, s: CGFloat) -> some View {
        let ctx = FaceContext(content: content, colors: colors, s: s)
        switch (content.style, layout) {
        case (.manifeste, .square): ManifesteFace.Square(ctx: ctx)
        case (.manifeste, .wide): ManifesteFace.Wide(ctx: ctx)
        case (.contour, .square): ContourFace.Square(ctx: ctx)
        case (.contour, .wide): ContourFace.Wide(ctx: ctx)
        case (.defonce, .square): DefonceFace.Square(ctx: ctx)
        case (.defonce, .wide): DefonceFace.Wide(ctx: ctx)
        case (.debord, .square): DebordFace.Square(ctx: ctx)
        case (.debord, .wide): DebordFace.Wide(ctx: ctx)
        case (.motamot, .square): MotAMotFace.Square(ctx: ctx)
        case (.motamot, .wide): MotAMotFace.Wide(ctx: ctx)
        case (.affiche, .square): AfficheFace.Square(ctx: ctx)
        case (.affiche, .wide): AfficheFace.Wide(ctx: ctx)
        case (.signal, .square): SignalFace.Square(ctx: ctx)
        case (.signal, .wide): SignalFace.Wide(ctx: ctx)
        case (.large, .square): LargeFace.Square(ctx: ctx)
        case (.large, .wide): LargeFace.Wide(ctx: ctx)
        case (.didone, .square): DidoneFace.Square(ctx: ctx)
        case (.didone, .wide): DidoneFace.Wide(ctx: ctx)
        case (.grotesque, .square): GrotesqueFace.Square(ctx: ctx)
        case (.grotesque, .wide): GrotesqueFace.Wide(ctx: ctx)
        case (.machine, .square): MachineFace.Square(ctx: ctx)
        case (.machine, .wide): MachineFace.Wide(ctx: ctx)
        case (.editorial, .square): EditorialFace.Square(ctx: ctx)
        case (.editorial, .wide): EditorialFace.Wide(ctx: ctx)
        }
    }

    // MARK: Écran verrouillé

    private var accessoryRectangular: some View {
        let ctx = FaceContext(content: content, colors: colors, s: 1)
        return Group {
            switch content.style {
            case .manifeste, .contour, .defonce, .debord, .motamot: FillRectangular(ctx: ctx)
            case .affiche: AfficheFace.Rectangular(ctx: ctx)
            case .signal: SignalFace.Rectangular(ctx: ctx)
            case .large: LargeFace.Rectangular(ctx: ctx)
            case .didone: DidoneFace.Rectangular(ctx: ctx)
            case .grotesque: GrotesqueFace.Rectangular(ctx: ctx)
            case .machine: MachineFace.Rectangular(ctx: ctx)
            case .editorial: EditorialFace.Rectangular(ctx: ctx)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var accessoryCircular: some View {
        let ctx = FaceContext(content: content, colors: colors, s: 1)
        let (numberSpec, unitSpec, numberSize, unitSize): (TypeSpec, TypeSpec, CGFloat, CGFloat) = switch content.style {
        case .manifeste, .motamot: (StyleBook.Manifeste.number, StyleBook.Manifeste.unit, 38, 8)
        case .contour: (StyleBook.Contour.number, StyleBook.Large.unit, 24, 8)
        case .defonce: (StyleBook.Defonce.number, StyleBook.Signal.unit, 36, 10)
        case .debord: (StyleBook.Debord.number, StyleBook.Grotesque.unit, 28, 9)
        case .affiche: (StyleBook.Affiche.number, StyleBook.Affiche.unit, 38, 8)
        case .signal: (StyleBook.Signal.number, StyleBook.Signal.unit, 36, 10)
        case .large: (StyleBook.Large.number, StyleBook.Large.unit, 24, 8)
        case .didone: (StyleBook.Didone.number, StyleBook.Didone.unit, 27, 9)
        case .grotesque: (StyleBook.Grotesque.number, StyleBook.Grotesque.unit, 28, 9)
        case .machine: (StyleBook.Machine.number, StyleBook.Machine.unit, 24, 9)
        case .editorial: (StyleBook.Editorial.number, StyleBook.Editorial.unit, 30, 11)
        }
        let number: String
        let unit: String
        if content.hasArrived {
            number = content.style == .machine ? content.arrivalPhrase : "—"
            unit = ""
        } else if content.style == .machine {
            number = String(content.primary.dropFirst(2))
            unit = String(content.primary.prefix(2))  // « J− » ou « J+ »
        } else {
            number = "\(content.days)"
            unit = HoraFormat.dayUnit(content.days)
        }
        return ZStack {
            #if os(iOS)
            if inWidget {
                AccessoryWidgetBackground()
            } else {
                Circle().fill(ctx.colors.ink.opacity(0.14))
            }
            #else
            Circle().fill(ctx.colors.ink.opacity(0.14))
            #endif
            VStack(spacing: 0) {
                if content.style == .machine && !unit.isEmpty {
                    Text(unit).hora(unitSpec, unitSize).foregroundStyle(ctx.colors.ink)
                }
                Text(number).hora(numberSpec, numberSize).foregroundStyle(ctx.colors.ink).widgetAccentable()
                if content.style != .machine && !unit.isEmpty {
                    Text(unitSpec.cased(unit)).hora(unitSpec, unitSize).foregroundStyle(ctx.colors.ink)
                }
            }
            .padding(6)
        }
    }
}

/// Ce dont une mise en page a besoin.
struct FaceContext {
    let content: FaceContent
    let colors: FaceColors
    /// Facteur d'échelle par rapport au petit widget.
    let s: CGFloat

    var c: FaceContent { content }
    var hasMotto: Bool { !content.motto.trimmingCharacters(in: .whitespaces).isEmpty }

    func motto(_ spec: TypeSpec, _ size: CGFloat) -> some View {
        let text = spec.cased(content.motto)
        return Text(text).hora(spec, size * s).foregroundStyle(colors.motto)
    }

    func text(_ string: String, _ spec: TypeSpec, _ size: CGFloat) -> some View {
        Text(spec.cased(string)).hora(spec, size * s).foregroundStyle(colors.ink)
    }

    func secondary(_ spec: TypeSpec, _ size: CGFloat, alignment: Alignment) -> some View {
        SecondaryView(line: content.secondary, spec: spec, size: size * s, alignment: alignment)
            .foregroundStyle(colors.ink)
    }
}

/// La ligne secondaire : texte ordinaire, ou texte minuterie du système dans un widget.
struct SecondaryView: View {
    let line: SecondaryLine
    let spec: TypeSpec
    let size: CGFloat
    var alignment: Alignment = .center

    @Environment(\.isLuminanceReduced) private var luminanceReduced

    var body: some View {
        switch line {
        case .none:
            EmptyView()
        case .text(let string):
            Text(string).hora(spec, size)
        case .liveTimer(let range, let countsDown):
            if luminanceReduced {
                // Toujours allumé : le système masquerait les secondes ; on n'affiche que les jours.
                EmptyView()
            } else {
                // Le texte minuterie s'étire sur toute la largeur disponible dans un widget :
                // on le contraint à la largeur d'un gabarit invisible de même police.
                Text("00:00:00")
                    .font(spec.font(size))
                    .tracking(spec.tracking(size))
                    .lineLimit(1)
                    .hidden()
                    .overlay(alignment: alignment) {
                        Text(timerInterval: range, countsDown: countsDown)
                            .font(spec.font(size))
                            .tracking(spec.tracking(size))
                            .monospacedDigit()
                            .lineLimit(1)
                            .multilineTextAlignment(textAlignment)
                    }
            }
        }
    }

    private var textAlignment: TextAlignment {
        switch alignment {
        case .leading, .topLeading, .bottomLeading: .leading
        case .trailing, .topTrailing, .bottomTrailing: .trailing
        default: .center
        }
    }
}

// MARK: - Conteneur des épreuves (app)

/// Une face dans son cadre de widget : fond, coins arrondis et marges, pour l'atelier et la liste.
struct ProofFrame: View {
    let content: FaceContent
    let family: FaceFamily
    let colors: FaceColors
    var scale: CGFloat = 1

    var body: some View {
        let size = family.proofSize
        Group {
            switch family {
            case .rectangular, .circular, .inline:
                CountdownFace(content: content, family: family, colors: colors)
                    .frame(width: size.width, height: size.height)
            default:
                CountdownFace(content: content, family: family, colors: colors)
                    .padding(16)
                    .environment(\.faceOuterMargins, EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
                    .frame(width: size.width, height: size.height)
                    .background(colors.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
        .scaleEffect(scale)
        .frame(width: size.width * scale, height: size.height * scale)
    }
}
