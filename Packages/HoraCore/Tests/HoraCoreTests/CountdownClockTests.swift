import XCTest
@testable import HoraCore

final class CountdownClockTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let paris = TimeZone(identifier: "Europe/Paris")!

    func seconds(_ d: Int, _ h: Int, _ m: Int, _ s: Int) -> TimeInterval {
        TimeInterval(d * 86_400 + h * 3_600 + m * 60 + s)
    }

    // MARK: Lecture

    func testReadingUntil() {
        let target = now.addingTimeInterval(seconds(127, 4, 12, 57))
        let r = CountdownClock.reading(target: target, direction: .until, at: now)
        XCTAssertEqual([r.days, r.hours, r.minutes, r.seconds], [127, 4, 12, 57])
        XCTAssertFalse(r.hasArrived)
        XCTAssertEqual(r.effectiveDirection, .until)
    }

    func testReadingUntilRoundsUpFractions() {
        let target = now.addingTimeInterval(0.4)
        let r = CountdownClock.reading(target: target, direction: .until, at: now)
        XCTAssertEqual(r.totalSeconds, 1, "il reste 0:00:01 jusqu'à l'instant exact")
    }

    func testArrival() {
        let target = now.addingTimeInterval(-10)
        let r = CountdownClock.reading(target: target, direction: .until, at: now)
        XCTAssertTrue(r.hasArrived)
        XCTAssertEqual(r.totalSeconds, 0)
        XCTAssertTrue(CountdownClock.reading(target: now, direction: .until, at: now).hasArrived)
    }

    func testSinceNeverArrives() {
        let start = now.addingTimeInterval(-seconds(43, 1, 2, 3))
        let r = CountdownClock.reading(target: start, direction: .since, at: now)
        XCTAssertEqual([r.days, r.hours, r.minutes, r.seconds], [43, 1, 2, 3])
        XCTAssertFalse(r.hasArrived)
    }

    func testSinceInTheFutureCountsDownFirst() {
        let start = now.addingTimeInterval(seconds(2, 0, 0, 0))
        let r = CountdownClock.reading(target: start, direction: .since, at: now)
        XCTAssertEqual(r.effectiveDirection, .until)
        XCTAssertEqual(r.days, 2)
        XCTAssertFalse(r.hasArrived)
    }

    func testWeeks() {
        let target = now.addingTimeInterval(seconds(127, 0, 0, 0))
        let r = CountdownClock.reading(target: target, direction: .until, at: now)
        XCTAssertEqual(r.weeks, 18)
        XCTAssertEqual(r.daysAfterWeeks, 1)
    }

    /// Décision : blocs de 24 h. Au passage à l'heure d'été, le compte reste continu.
    func testDaylightSavingDoesNotJump() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = paris
        // Passage à l'heure d'été en France : 29 mars 2026, 2 h → 3 h.
        let before = cal.date(from: DateComponents(year: 2026, month: 3, day: 28, hour: 12))!
        let target = cal.date(from: DateComponents(year: 2026, month: 4, day: 2, hour: 12))!
        var previous = CountdownClock.reading(target: target, direction: .until, at: before).totalSeconds
        var t = before
        while t < target {
            t = t.addingTimeInterval(60)
            let current = CountdownClock.reading(target: target, direction: .until, at: t).totalSeconds
            XCTAssertEqual(previous - current, 60, "aucun saut d'une heure")
            previous = current
        }
        // 5 jours calendaires, mais 4 jours et 23 heures de durée réelle.
        let r = CountdownClock.reading(target: target, direction: .until, at: before)
        XCTAssertEqual(r.days, 4)
        XCTAssertEqual(r.hours, 23)
    }

    // MARK: Blocs du widget

    func testDayBlockUntil() throws {
        let target = now.addingTimeInterval(seconds(127, 4, 12, 57))
        let block = try XCTUnwrap(CountdownClock.dayBlock(target: target, direction: .until, at: now))
        XCTAssertEqual(block.days, 127)
        XCTAssertTrue(block.countsDown)
        XCTAssertEqual(block.end.timeIntervalSince(now), seconds(0, 4, 12, 57))
        XCTAssertEqual(block.timerInterval.upperBound, block.end)
        XCTAssertEqual(block.timerInterval.upperBound.timeIntervalSince(block.timerInterval.lowerBound), 86_400)
        // Ce que le système affichera : la fin du bloc moins maintenant.
        XCTAssertLessThan(block.end.timeIntervalSince(now), 86_400)
    }

    func testDayBlockOnBoundary() throws {
        let target = now.addingTimeInterval(seconds(3, 0, 0, 0))
        let block = try XCTUnwrap(CountdownClock.dayBlock(target: target, direction: .until, at: now))
        XCTAssertEqual(block.days, 2)
        XCTAssertEqual(block.end.timeIntervalSince(now), 86_400)
    }

    func testDayBlockLastDay() throws {
        let target = now.addingTimeInterval(seconds(0, 5, 0, 0))
        let block = try XCTUnwrap(CountdownClock.dayBlock(target: target, direction: .until, at: now))
        XCTAssertEqual(block.days, 0)
        XCTAssertEqual(block.end, target)
    }

    func testDayBlockArrivedIsNil() {
        XCTAssertNil(CountdownClock.dayBlock(target: now, direction: .until, at: now))
    }

    func testDayBlockSince() throws {
        let start = now.addingTimeInterval(-seconds(43, 1, 2, 3))
        let block = try XCTUnwrap(CountdownClock.dayBlock(target: start, direction: .since, at: now))
        XCTAssertEqual(block.days, 43)
        XCTAssertFalse(block.countsDown)
        XCTAssertEqual(now.timeIntervalSince(block.timerInterval.lowerBound), seconds(0, 1, 2, 3))
        XCTAssertEqual(block.end.timeIntervalSince(block.timerInterval.lowerBound), 86_400)
    }

    /// Les blocs successifs s'enchaînent sans trou ni chevauchement, et les jours décroissent d'un.
    func testBlocksChain() throws {
        let target = now.addingTimeInterval(seconds(5, 7, 30, 0))
        var t = now
        var expected = 5
        while let block = CountdownClock.dayBlock(target: target, direction: .until, at: t) {
            XCTAssertEqual(block.days, expected)
            t = block.end
            expected -= 1
        }
        XCTAssertEqual(t, target)
        XCTAssertEqual(expected, -1)
    }

    // MARK: Chronologie

    func testTimelineUntilFull() {
        let target = now.addingTimeInterval(seconds(3, 2, 0, 0))
        let dates = CountdownClock.timelineDates(target: target, direction: .until, precision: .full, from: now)
        XCTAssertEqual(dates.map { $0.timeIntervalSince(now) },
                       [0, seconds(0, 2, 0, 0), seconds(1, 2, 0, 0), seconds(2, 2, 0, 0), seconds(3, 2, 0, 0)])
        XCTAssertEqual(dates.last, target, "la dernière entrée est l'arrivée")
    }

    func testTimelineHourly() {
        let target = now.addingTimeInterval(seconds(1, 0, 30, 0))
        let dates = CountdownClock.timelineDates(target: target, direction: .until, precision: .daysHours, from: now, limit: 5)
        XCTAssertEqual(dates.count, 5)
        XCTAssertEqual(dates[1].timeIntervalSince(now), 30 * 60)
        XCTAssertEqual(dates[2].timeIntervalSince(now), 90 * 60)
    }

    func testTimelineSinceIsLimited() {
        let start = now.addingTimeInterval(-seconds(10, 6, 0, 0))
        let dates = CountdownClock.timelineDates(target: start, direction: .since, precision: .full, from: now, limit: 10)
        XCTAssertEqual(dates.count, 10)
        XCTAssertEqual(dates[1].timeIntervalSince(now), seconds(0, 18, 0, 0))
        XCTAssertEqual(dates[2].timeIntervalSince(now), seconds(1, 18, 0, 0))
    }

    func testTimelineSinceFutureStartSwitchesDirection() {
        let start = now.addingTimeInterval(seconds(1, 12, 0, 0))
        let dates = CountdownClock.timelineDates(target: start, direction: .since, precision: .full, from: now, limit: 5)
        XCTAssertEqual(dates.map { $0.timeIntervalSince(now) },
                       [0, seconds(0, 12, 0, 0), seconds(1, 12, 0, 0), seconds(2, 12, 0, 0), seconds(3, 12, 0, 0)])
    }

    func testTimelineAfterArrival() {
        let dates = CountdownClock.timelineDates(target: now.addingTimeInterval(-5), direction: .until, precision: .full, from: now)
        XCTAssertEqual(dates, [now])
    }
}

final class HoraFormatTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func reading(_ d: Int, _ h: Int, _ m: Int, _ s: Int) -> ClockReading {
        CountdownClock.reading(target: now.addingTimeInterval(TimeInterval(d * 86_400 + h * 3_600 + m * 60 + s)),
                               direction: .until, at: now)
    }

    func testAppTimer() {
        XCTAssertEqual(HoraFormat.appTimer(reading(127, 4, 12, 57)), "04\u{2009}:\u{2009}12\u{2009}:\u{2009}57")
    }

    func testWidgetTimer() {
        XCTAssertEqual(HoraFormat.widgetTimer(reading(0, 4, 12, 57)), "4:12:57")
        XCTAssertEqual(HoraFormat.widgetTimer(reading(0, 0, 9, 5)), "9:05")
    }

    func testUnits() {
        XCTAssertEqual(HoraFormat.dayUnit(0, .fr), "jour")
        XCTAssertEqual(HoraFormat.dayUnit(1, .fr), "jour")
        XCTAssertEqual(HoraFormat.dayUnit(2, .fr), "jours")
        XCTAssertEqual(HoraFormat.dayUnit(0, .en), "days")
        XCTAssertEqual(HoraFormat.dayUnit(1, .en), "day")
    }

    func testMachine() {
        XCTAssertEqual(HoraFormat.machineCount(127, direction: .until, .fr), "J\u{2212}127")
        XCTAssertEqual(HoraFormat.machineCount(43, direction: .since, .fr), "J+43")
        XCTAssertEqual(HoraFormat.machineCount(43, direction: .since, .en), "T+43")
    }

    func testArrivalDates() {
        let paris = TimeZone(identifier: "Europe/Paris")!
        var cal = Calendar(identifier: .gregorian); cal.timeZone = paris
        let d = cal.date(from: DateComponents(year: 2027, month: 4, day: 7, hour: 18, minute: 5))!
        XCTAssertEqual(HoraFormat.arrivalDate(d, style: .didone, timeZone: paris, withTime: true, .fr), "7 avril 2027 · 18:05")
        XCTAssertEqual(HoraFormat.arrivalDate(d, style: .grotesque, timeZone: paris, withTime: false, .fr), "07.04.2027")
        XCTAssertEqual(HoraFormat.arrivalDate(d, style: .machine, timeZone: paris, withTime: true, .fr), "2027-04-07 18:05")
        XCTAssertEqual(HoraFormat.arrivalDate(d, style: .editorial, timeZone: paris, withTime: false, .fr), "le 7 avril 2027")
        // Le fuseau du compteur fait foi, pas celui de l'appareil.
        let tokyo = TimeZone(identifier: "Asia/Tokyo")!
        XCTAssertEqual(HoraFormat.arrivalDate(d, style: .machine, timeZone: tokyo, withTime: true, .fr), "2027-04-08 01:05")
    }

    func testSentence() {
        let s = CountdownSnapshot(motto: "Every Second Counts", target: now.addingTimeInterval(127 * 86_400 + 60))
        XCTAssertEqual(HoraFormat.sentence(s, at: now, .fr), "127\u{202F}jours, Every Second Counts")
        XCTAssertEqual(HoraFormat.spoken(s, at: now, .fr), "Il reste 127 jours avant Every Second Counts.")
    }
}

final class FaceContentTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func testWidgetLiveUsesBlock() {
        let s = CountdownSnapshot(motto: "M", target: now.addingTimeInterval(127 * 86_400 + 100))
        let c = FaceContentBuilder.make(s, at: now, rendering: .widgetLive, language: .fr)
        XCTAssertEqual(c.primary, "127")
        XCTAssertEqual(c.unit, "jours")
        guard case let .liveTimer(range, countsDown) = c.secondary else { return XCTFail() }
        XCTAssertTrue(countsDown)
        XCTAssertEqual(range.upperBound.timeIntervalSince(now), 100)
    }

    func testMachineAndWeeks() {
        var s = CountdownSnapshot(motto: "M", target: now.addingTimeInterval(127 * 86_400 + 100), style: .machine)
        XCTAssertEqual(FaceContentBuilder.make(s, at: now, rendering: .app, language: .fr).primary, "J\u{2212}127")
        s.precision = .weeksDays
        s.style = .didone
        let c = FaceContentBuilder.make(s, at: now, rendering: .app, language: .fr)
        XCTAssertEqual(c.primary, "18")
        XCTAssertEqual(c.unit, "semaines")
        XCTAssertEqual(c.secondary, .text("et 1\u{202F}jour"))
    }

    func testArrivedState() {
        let s = CountdownSnapshot(motto: "M", target: now.addingTimeInterval(-60), style: .editorial)
        let c = FaceContentBuilder.make(s, at: now, rendering: .widgetLive, language: .fr)
        XCTAssertTrue(c.hasArrived)
        XCTAssertEqual(c.arrivalPhrase, "C'est arrivé.")
        XCTAssertEqual(c.secondary, .none)
    }

    func testStyleOverride() {
        let s = CountdownSnapshot(motto: "M", target: now.addingTimeInterval(86_400 * 3), style: .didone)
        XCTAssertEqual(FaceContentBuilder.make(s, at: now, rendering: .app, style: .machine, language: .fr).style, .machine)
    }
}

final class SnapshotStoreTests: XCTestCase {
    func testRoundTripAndNoOpSave() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("c.json")
        let store = SnapshotStore(fileURL: url)
        XCTAssertEqual(store.load(), [])
        let a = CountdownSnapshot(motto: "A", target: Date(timeIntervalSince1970: 2_000_000_000), sortIndex: 1)
        let b = CountdownSnapshot(motto: "B", target: Date(timeIntervalSince1970: 1_900_000_000), sortIndex: 0)
        XCTAssertTrue(try store.save([a, b]))
        XCTAssertEqual(store.load().map(\.motto), ["B", "A"])
        XCTAssertFalse(try store.save([b, a]), "même contenu : pas d'écriture")
        XCTAssertEqual(store.countdown(id: a.id)?.motto, "A")
    }

    func testDefaultCountdownIsNextUpcoming() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        let store = SnapshotStore(fileURL: url)
        let past = CountdownSnapshot(motto: "passé", target: now.addingTimeInterval(-10))
        let far = CountdownSnapshot(motto: "loin", target: now.addingTimeInterval(1000))
        let near = CountdownSnapshot(motto: "proche", target: now.addingTimeInterval(100))
        try store.save([past, far, near])
        XCTAssertEqual(store.defaultCountdown(at: now)?.motto, "proche")
    }
}

final class PaletteTests: XCTestCase {
    func testEveryStyleHasADefaultPalette() {
        for style in StyleID.allCases {
            XCTAssertNotNil(PaletteLibrary.palette(id: PaletteLibrary.defaultID(for: style)), "\(style)")
        }
    }

    func testIdentifiersAreUnique() {
        XCTAssertEqual(Set(PaletteLibrary.all.map(\.id)).count, PaletteLibrary.all.count)
    }

    /// Chaque palette fournie reste lisible : contraste texte/fond d'au moins 4,5:1, en clair et en sombre.
    func testPalettesAreReadable() {
        for p in PaletteLibrary.all {
            for c in [p.light, p.dark] {
                XCTAssertGreaterThanOrEqual(CustomColors.contrast(c.ink, c.background), 4.5, "\(p.name)")
            }
        }
    }

    func testResolutionOrder() {
        let custom = CustomColors(background: 0x123456, ink: 0xFFFFFF, accent: 0xFF0000)
        XCTAssertEqual(PaletteLibrary.resolve(style: .affiche, paletteID: nil, custom: nil, dark: false).background, 0xC4361A)
        XCTAssertEqual(PaletteLibrary.resolve(style: .affiche, paletteID: "sauge", custom: nil, dark: true).background, 0x17211A)
        XCTAssertEqual(PaletteLibrary.resolve(style: .affiche, paletteID: "custom", custom: custom, dark: true).background, 0x123456)
        // Une palette inconnue (supprimée d'une version future) retombe sur celle du style.
        XCTAssertEqual(PaletteLibrary.resolve(style: .large, paletteID: "disparue", custom: nil, dark: false).background, 0xC9D4BC)
    }

    func testContrast() {
        XCTAssertEqual(CustomColors.contrast(0x000000, 0xFFFFFF), 21, accuracy: 0.01)
        XCTAssertEqual(CustomColors.contrast(0x777777, 0x777777), 1, accuracy: 0.01)
    }

    func testOldSnapshotsStillDecode() throws {
        let json = #"{"version":1,"countdowns":[{"id":"6F1C2A3B-0000-4000-8000-000000000001","motto":"A","target":2000000000,"timeZoneID":"Europe/Paris","direction":"until","precision":"full","style":"didone","tone":"system","accent":false,"sortIndex":0}]}"#
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        try Data(json.utf8).write(to: url)
        let loaded = SnapshotStore(fileURL: url).load()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertNil(loaded[0].paletteID)
        XCTAssertNil(loaded[0].customColors)
    }
}

final class TextLayoutTests: XCTestCase {
    func testMottoLines() {
        XCTAssertEqual(TextLayout.lines("Every Second Counts"), ["Every", "Second", "Counts"])
        XCTAssertEqual(TextLayout.lines("Amsterdam"), ["Ams", "ter", "dam"])
        XCTAssertEqual(TextLayout.lines("Amsterdam", maxLines: 2), ["Amsterdam"])
        XCTAssertEqual(TextLayout.lines("Encore"), ["Enc", "ore"])
        XCTAssertEqual(TextLayout.lines("Avant la sortie du livre").count, 4)
        XCTAssertEqual(TextLayout.lines("Every Second Counts", maxLines: 2).count, 2)
        XCTAssertEqual(TextLayout.lines("  "), [])
    }

    func testFrenchSpelling() {
        let cases: [(Int, String)] = [
            (0, "zéro"), (1, "un"), (17, "dix-sept"), (21, "vingt et un"), (71, "soixante et onze"),
            (80, "quatre-vingts"), (81, "quatre-vingt-un"), (91, "quatre-vingt-onze"), (100, "cent"),
            (127, "cent vingt-sept"), (200, "deux cents"), (365, "trois cent soixante-cinq"),
            (1000, "mille"), (2027, "deux mille vingt-sept"), (80_000, "quatre-vingt mille"), (200_000, "deux cent mille"),
        ]
        for (n, expected) in cases { XCTAssertEqual(TextLayout.spelled(n, .fr), expected, "\(n)") }
    }

    func testEnglishSpelling() {
        XCTAssertEqual(TextLayout.spelled(127, .en), "one hundred twenty-seven")
        XCTAssertEqual(TextLayout.spelled(40, .en), "forty")
        XCTAssertEqual(TextLayout.spelled(2027, .en), "two thousand twenty-seven")
    }

    func testMotAMotContent() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let s = CountdownSnapshot(motto: "M", target: now.addingTimeInterval(127 * 86_400 + 100), style: .motamot)
        let c = FaceContentBuilder.make(s, at: now, rendering: .widgetLive, language: .fr)
        XCTAssertEqual(c.primary, "cent vingt-sept jours")
        XCTAssertEqual(c.unit, "")
    }

    func testTexture() {
        XCTAssertEqual(PaletteColors.mix(0x000000, 0xFFFFFF, 0.5), 0x808080)
        XCTAssertEqual(PaletteColors(0xC4361A, 0xF6EEE3, 0).texture, PaletteColors.mix(0xC4361A, 0xF6EEE3, 0.16))
        for style in StyleID.allCases { XCTAssertNotNil(PaletteLibrary.palette(id: PaletteLibrary.defaultID(for: style))) }
    }
}
