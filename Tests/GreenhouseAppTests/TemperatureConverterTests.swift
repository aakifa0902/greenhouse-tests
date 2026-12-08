import XCTest
@testable import GreenhouseApp

final class TemperatureConverterTests: XCTestCase {

    var converter: TemperatureConverter!

    override func setUp() {
        super.setUp()
        converter = TemperatureConverter()   // runs before every test
    }

    override func tearDown() {
        converter = nil
        super.tearDown()
    }

    // ---------- 1a: standard conversions ----------

    func testKelvinToCelsius_300K() throws {
        let c = try converter.celsius(fromKelvin: 300)
        XCTAssertEqual(c, 26.85, accuracy: 0.001)
    }

    func testKelvinToFahrenheit_300K() throws {
        let f = try converter.fahrenheit(fromKelvin: 300)
        XCTAssertEqual(f, 80.33, accuracy: 0.001)
    }

    func testFreezingPoint() throws {
        XCTAssertEqual(try converter.celsius(fromKelvin: 273.15), 0, accuracy: 0.001)
        XCTAssertEqual(try converter.fahrenheit(fromKelvin: 273.15), 32, accuracy: 0.001)
    }

    func testBoilingPoint() throws {
        XCTAssertEqual(try converter.celsius(fromKelvin: 373.15), 100, accuracy: 0.001)
        XCTAssertEqual(try converter.fahrenheit(fromKelvin: 373.15), 212, accuracy: 0.001)
    }

    func testRoomTemperature() throws {
        XCTAssertEqual(try converter.celsius(fromKelvin: 293.15), 20, accuracy: 0.001)
        XCTAssertEqual(try converter.fahrenheit(fromKelvin: 293.15), 68, accuracy: 0.001)
    }

    func testCelsiusAndFahrenheitAreConsistent() throws {
        for kelvin in [280.0, 290.0, 300.0, 310.0, 350.0] {
            let c = try converter.celsius(fromKelvin: kelvin)
            let f = try converter.fahrenheit(fromKelvin: kelvin)
            // Fahrenheit must match the Celsius value
            XCTAssertEqual(f, c * 9 / 5 + 32, accuracy: 0.0001)
            // converting back must return the original Kelvin value
            XCTAssertEqual((f - 32) * 5 / 9 + 273.15, kelvin, accuracy: 0.0001)
        }
    }

    // ---------- 1b: edge cases and invalid values ----------

    func testAbsoluteZero() throws {
        XCTAssertEqual(try converter.celsius(fromKelvin: 0), -273.15, accuracy: 0.001)
        XCTAssertEqual(try converter.fahrenheit(fromKelvin: 0), -459.67, accuracy: 0.001)
    }

    func testNilReadingThrowsMissingReading() {
        XCTAssertThrowsError(try converter.celsius(fromKelvin: nil)) { error in
            XCTAssertEqual(error as? TemperatureError, .missingReading)
        }
        XCTAssertThrowsError(try converter.fahrenheit(fromKelvin: nil)) { error in
            XCTAssertEqual(error as? TemperatureError, .missingReading)
        }
    }

    func testBelowAbsoluteZeroThrows() {
        XCTAssertThrowsError(try converter.celsius(fromKelvin: -1)) { error in
            XCTAssertEqual(error as? TemperatureError, .belowAbsoluteZero(-1))
        }
        XCTAssertThrowsError(try converter.fahrenheit(fromKelvin: -273.15)) { error in
            XCTAssertEqual(error as? TemperatureError, .belowAbsoluteZero(-273.15))
        }
    }

    func testTooHighReadingThrowsOutOfRange() {
        XCTAssertThrowsError(try converter.celsius(fromKelvin: 1000)) { error in
            XCTAssertEqual(error as? TemperatureError, .outOfRange(1000))
        }
    }

    func testSensorLimitBoundary() throws {
        XCTAssertNoThrow(try converter.celsius(fromKelvin: 400))        // allowed
        XCTAssertThrowsError(try converter.celsius(fromKelvin: 400.01)) // too high
    }

    func testInfinityThrowsOutOfRange() {
        XCTAssertThrowsError(try converter.celsius(fromKelvin: Double.infinity)) { error in
            XCTAssertEqual(error as? TemperatureError, .outOfRange(Double.infinity))
        }
    }

    func testNotANumberThrowsOutOfRange() {
        XCTAssertThrowsError(try converter.celsius(fromKelvin: Double.nan)) { error in
            guard case TemperatureError.outOfRange = error else {
                return XCTFail("Expected outOfRange but got \(error)")
            }
        }
    }

    func testSuddenSpikeIsDetected() {
        XCTAssertTrue(converter.isSpike(previous: 298, current: 350))
    }

    func testNormalFluctuationIsNotASpike() {
        XCTAssertFalse(converter.isSpike(previous: 298, current: 299.5))
        XCTAssertFalse(converter.isSpike(previous: 298, current: 308))  // exactly 10 is allowed
    }
}
