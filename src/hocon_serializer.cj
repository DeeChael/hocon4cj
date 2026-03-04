package hocon4cj

import std.core.*
import std.collection.*
import std.math.*

public class HoconSerializerBuilder {

    private var forceQuoted: Bool = false
    private var prettyPrint: Bool = false
    private var indentSize0: Int64 = 4

    protected init() {
    }

    public func enableForceQuoted(): HoconSerializerBuilder {
        this.forceQuoted = true
        return this
    }

    public func disableForceQuoted(): HoconSerializerBuilder {
        this.forceQuoted = false
        return this
    }

    public func enablePrettyPrint(): HoconSerializerBuilder {
        this.prettyPrint = true
        return this
    }

    public func disablePrettyPrint(): HoconSerializerBuilder {
        this.prettyPrint = false
        return this
    }

    public func indentSize(size: Int): HoconSerializerBuilder {
        this.indentSize0 = size
        return this
    }

    public func build(): HoconSerializer {
        return HoconSerializer(
            this.forceQuoted,
            this.prettyPrint,
            this.indentSize0
        )
    }

}

public class HoconSerializer {

    public static func default(): HoconSerializer {
        return HoconSerializer(
            false,
            false,
            4
        )
    }

    public static func builder(): HoconSerializerBuilder {
        return HoconSerializerBuilder()
    }

    private var indentLevel: Int64 = 0

    private let forceQuoted: Bool
    private let prettyPrint: Bool
    private let indentSize: Int64

    protected init(
        forceQuoted: Bool,
        prettyPrint: Bool,
        indentSize: Int64
    ) {
        this.forceQuoted = forceQuoted
        this.prettyPrint = prettyPrint
        this.indentSize = indentSize
    }

    public func serialize(value: HoconValue): String {
        let sb = StringBuilder()
        write(value, sb)
        return sb.toString()
    }

    private func write(value: HoconValue, sb: StringBuilder): Unit {
        match (value) {
            case v: HoconObject => writeObject(v, sb)
            case v: HoconArray => writeArray(v, sb)
            case v: HoconString => writeString(v, sb)
            case v: HoconNumber => writeNumber(v, sb)
            case v: HoconBool => sb.append(if (v.value) { "true" } else { "false" })
            case v: HoconNull => sb.append("null")
            case _ => ()
        }
    }

    private func writeObject(obj: HoconObject, sb: StringBuilder): Unit {
        sb.append("{")
        if (this.prettyPrint) { sb.append("\n") }
        
        indentLevel++
        var first = true
        for ((k, v) in obj.fields) {
            if (!first && !this.prettyPrint) { sb.append(", ") }
            
            if (this.prettyPrint) { writeIndent(sb) }
            
            writeKey(k, sb)
            sb.append(if (this.prettyPrint) { ": " } else { ":" })
            
            write(v, sb)
            
            if (this.prettyPrint) { sb.append("\n") }
            first = false
        }
        indentLevel--
        
        if (this.prettyPrint) { writeIndent(sb) }
        sb.append("}")
    }

    private func writeArray(arr: HoconArray, sb: StringBuilder): Unit {
        sb.append("[")
        if (this.prettyPrint && arr.elements.size > 0) { sb.append("\n") }
        
        indentLevel++
        for (i in 0..arr.elements.size) {
            if (this.prettyPrint) { writeIndent(sb) }
            
            write(arr.elements[i], sb)
            
            if (i < arr.elements.size - 1) {
                sb.append(if (this.prettyPrint) { ",\n" } else { ", " })
            } else if (this.prettyPrint) {
                sb.append("\n")
            }
        }
        indentLevel--
        
        if (this.prettyPrint && arr.elements.size > 0) { writeIndent(sb) }
        sb.append("]")
    }

    private func writeString(v: HoconString, sb: StringBuilder): Unit {
        if (this.forceQuoted || needsQuoting(v.value)) {
            sb.append("\"")
            sb.append(v.value)
            sb.append("\"")
        } else {
            sb.append(v.value)
        }
    }

    private func writeNumber(v: HoconNumber, sb: StringBuilder): Unit {
        let num = v.value
        if (num == floor(num)) {
            sb.append(Int64(num).toString())
        } else {
            var s = num.toString()
            if (s.contains(".")) {
                while (s.endsWith("0")) {
                    s = s[0..(s.size - 1)]
                }
                if (s.endsWith(".")) {
                    s = s[0..(s.size - 1)]
                }
            }
            sb.append(s)
        }
    }

    private func writeKey(key: String, sb: StringBuilder): Unit {
        if (this.forceQuoted || needsQuoting(key)) {
            sb.append("\"")
            sb.append(key)
            sb.append("\"")
        } else {
            sb.append(key)
        }
    }

    private func needsQuoting(s: String): Bool {
        if (s.isEmpty()) { return true }
        for (ch in s.toArray()) {
            if (ch <= 32 || ch == 123 || ch == 125 || ch == 91 || ch == 93 || 
                ch == 58 || ch == 61 || ch == 44 || ch == 34 || ch == 35) {
                return true
            }
        }
        return s == "true" || s == "false" || s == "null"
    }

    private func writeIndent(sb: StringBuilder): Unit {
        for (_ in 0..(indentLevel * this.indentSize)) {
            sb.append(" ")
        }
    }

}