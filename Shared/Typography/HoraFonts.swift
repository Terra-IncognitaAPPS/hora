import CoreText
import os
import SwiftUI

/// Les fichiers de polices embarqués (SIL OFL), dans `Resources/Fonts`.
enum HoraTypeface: String, CaseIterable {
    case bodoni = "BodoniModa-Regular"
    case bodoniItalic = "BodoniModa-Italic"
    case garamond = "EBGaramond-Regular"
    case garamondItalic = "EBGaramond-Italic"
    case interTight = "InterTight-Regular"
    case plexMono = "IBMPlexMono-Regular"
    case plexMonoMedium = "IBMPlexMono-Medium"
    case archivo = "Archivo-SemiBold"
    case bebas = "BebasNeue-Regular"
    case unbounded = "Unbounded-Regular"

    var fileName: String {
        switch self {
        case .bodoni: "BodoniModa"
        case .bodoniItalic: "BodoniModa-Italic"
        case .garamond: "EBGaramond"
        case .garamondItalic: "EBGaramond-Italic"
        case .interTight: "InterTight"
        case .plexMono: "IBMPlexMono-Regular"
        case .plexMonoMedium: "IBMPlexMono-Medium"
        case .archivo: "Archivo"
        case .bebas: "BebasNeue-Regular"
        case .unbounded: "Unbounded"
        }
    }

    var hasWeightAxis: Bool {
        switch self {
        case .plexMono, .plexMonoMedium, .bebas: false
        default: true
        }
    }

    var hasOpticalSizeAxis: Bool { self == .bodoni || self == .bodoniItalic }
    var hasWidthAxis: Bool { self == .archivo }
}

/// Une spécification typographique : police, graisse, taille optique, fonctions OpenType.
struct TypeSpec {
    var face: HoraTypeface
    var weight: CGFloat? = nil
    var opticalSize: CGFloat? = nil
    /// Chasse, en pourcentage (axe « wdth » d'Archivo : 62 à 125).
    var width: CGFloat? = nil
    /// Fonctions OpenType activées : "tnum", "onum", "lnum", "smcp", "zero"…
    var features: [String] = []
    /// Approche, en em (multipliée par la taille).
    var trackingEm: CGFloat = 0
    var uppercase: Bool = false
    var lowercase: Bool = false

    func cased(_ text: String) -> String {
        uppercase ? text.uppercased() : lowercase ? text.lowercased() : text
    }

    func font(_ size: CGFloat) -> Font { HoraFonts.font(self, size: size) }
    func tracking(_ size: CGFloat) -> CGFloat { trackingEm * size }
}

enum HoraFonts {
    private static let logger = Logger(subsystem: "io.terra-incognita.hora", category: "fonts")
    private static let lock = NSLock()
    nonisolated(unsafe) private static var registered = false

    /// Enregistre les polices pour le processus. À appeler au lancement de l'app et du widget.
    static func registerAll(bundle: Bundle = .main) {
        lock.lock(); defer { lock.unlock() }
        guard !registered else { return }
        registered = true
        for face in HoraTypeface.allCases {
            guard let url = bundle.url(forResource: face.fileName, withExtension: "ttf") else {
                // Jamais de plantage : en version de développement, un plantage de l'extension
                // la retire de la galerie de widgets. Sans le fichier, Core Text prend une police de secours.
                logger.error("Police manquante dans le paquet : \(face.fileName, privacy: .public).ttf")
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }

    /// Construit une police Core Text avec ses axes variables et ses fonctions OpenType.
    ///
    /// Les chiffres elzéviriens (`onum`) et les petites capitales (`smcp`) ne s'obtiennent pas
    /// avec les modificateurs SwiftUI : ils passent par le descripteur de police.
    static func font(_ spec: TypeSpec, size: CGFloat) -> Font {
        Font(ctFont(spec, size: size))
    }

    /// La police Core Text d'une spécification, pour l'affichage ou la mesure.
    static func ctFont(_ spec: TypeSpec, size: CGFloat) -> CTFont {
        registerAll()
        var attributes: [String: Any] = [
            kCTFontNameAttribute as String: spec.face.rawValue,
            kCTFontSizeAttribute as String: size,
        ]
        var variations: [NSNumber: NSNumber] = [:]
        if let weight = spec.weight, spec.face.hasWeightAxis {
            variations[axis("wght")] = NSNumber(value: Double(weight))
        }
        if let width = spec.width, spec.face.hasWidthAxis {
            variations[axis("wdth")] = NSNumber(value: Double(width))
        }
        if spec.face.hasOpticalSizeAxis {
            // Taille optique : explicite, sinon la taille du corps, dans les bornes de l'axe (6–96).
            let opsz = min(max(spec.opticalSize ?? size, 6), 96)
            variations[axis("opsz")] = NSNumber(value: Double(opsz))
        }
        if !variations.isEmpty {
            attributes[kCTFontVariationAttribute as String] = variations
        }
        if !spec.features.isEmpty {
            attributes[kCTFontFeatureSettingsAttribute as String] = spec.features.map { tag in
                [kCTFontOpenTypeFeatureTag as String: tag, kCTFontOpenTypeFeatureValue as String: 1] as [String: Any]
            }
        }
        let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor, size, nil)
    }

    /// Largeur typographique d'un texte composé dans une spécification, approche comprise.
    static func width(_ text: String, _ spec: TypeSpec, size: CGFloat) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): ctFont(spec, size: size),
            NSAttributedString.Key(kCTKernAttributeName as String): spec.tracking(size),
        ]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: spec.cased(text), attributes: attributes))
        return CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    }

    /// Identifiant numérique d'un axe variable à partir de son étiquette (« wght » → 0x77676874).
    static func axis(_ tag: String) -> NSNumber {
        NSNumber(value: tag.utf8.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) })
    }
}

extension Text {
    /// Applique une spécification à une taille donnée, sur une seule ligne.
    func hora(_ spec: TypeSpec, _ size: CGFloat) -> some View {
        self.font(spec.font(size))
            .tracking(spec.tracking(size))
            .lineLimit(1)
            .minimumScaleFactor(0.4)
    }
}
