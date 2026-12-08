import Foundation

enum TemperatureError: Error, Equatable {
    case missingReading              // nil value from the sensor
    case belowAbsoluteZero(Double)   // colder than 0 K is impossible
    case outOfRange(Double)          // NaN, infinity or above the sensor limit
}

struct TemperatureConverter {
    static let absoluteZeroKelvin = 0.0
    static let maxSensorKelvin = 400.0   // about 126.85 C, assumed sensor limit

    // Returns the reading only if it is usable, otherwise throws
    func validate(_ kelvin: Double?) throws -> Double {
        guard let kelvin = kelvin else {
            throw TemperatureError.missingReading
        }
        guard kelvin.isFinite else {
            throw TemperatureError.outOfRange(kelvin)
        }
        guard kelvin >= TemperatureConverter.absoluteZeroKelvin else {
            throw TemperatureError.belowAbsoluteZero(kelvin)
        }
        guard kelvin <= TemperatureConverter.maxSensorKelvin else {
            throw TemperatureError.outOfRange(kelvin)
        }
        return kelvin
    }

    func celsius(fromKelvin kelvin: Double?) throws -> Double {
        let valid = try validate(kelvin)
        return valid - 273.15
    }

    func fahrenheit(fromKelvin kelvin: Double?) throws -> Double {
        let c = try celsius(fromKelvin: kelvin)
        return c * 9 / 5 + 32
    }

    // A sudden jump between two readings suggests a faulty sensor
    func isSpike(previous: Double, current: Double, maxChange: Double = 10) -> Bool {
        return abs(current - previous) > maxChange
    }
}
