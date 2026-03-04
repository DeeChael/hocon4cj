package hocon4cj

import std.collection.*
import std.unicode.*

sealed abstract class HoconValue <: ToString {
    public func toString(): String {
        return HoconSerializer.default().serialize(this)
    }
}

public class HoconObject <: HoconValue {

    protected let fields: HashMap<String, HoconValue> = HashMap<String, HoconValue>()

    public operator func [](key: String): ?HoconValue {
        return this.fields.get(key)
    }

}

public class HoconArray <: HoconValue {

    protected let elements: ArrayList<HoconValue> = ArrayList<HoconValue>()

    public operator func [](index: Int): HoconValue {
        return this.elements[index]
    }
    
}

public class HoconString <: HoconValue {

    public let value: String

    public init(value: String) {
        this.value = value
    }
    
}

public class HoconNumber <: HoconValue {

    protected let value: Float64

    public init(value: Float64) {
        this.value = value
    }

    func asInt8(): Int8 {
        return Int8(value)
    }

    func asInt16(): Int16 {
        return Int16(value)
    }

    func asInt32(): Int32 {
        return Int32(value)
    }

    func asInt64(): Int64 {
        return Int64(value)
    }

    func asUInt8(): UInt8 {
        return UInt8(value)
    }

    func asUInt16(): UInt16 {
        return UInt16(value)
    }

    func asUInt32(): UInt32 {
        return UInt32(value)
    }

    func asUInt64(): UInt64 {
        return UInt64(value)
    }

    func asFloat16(): Float16 {
        return Float16(value)
    }

    func asFloat32(): Float32 {
        return Float32(value)
    }

    func asFloat64(): Float64 {
        return Float64(value)
    }

}

public class HoconBool <: HoconValue {

    public let value: Bool

    public init(value: Bool) {
        this.value = value
    }

}

public class HoconNull <: HoconValue {
}