package hocon4cj

import std.convert.Parsable

public enum HoconTokenType <: Equatable<HoconTokenType> & ToString {
    LBRACE | 
    RBRACE | 
    LBRACKET | 
    RBRACKET | 
    COLON | 
    EQUALS | 
    COMMA | 
    STRING | 
    NUMBER | 
    BOOLEAN |
    EOF

    public func getId(): String {
        return match (this) {
            case LBRACE => "LBRACE"
            case RBRACE => "RBRACE"
            case LBRACKET => "LBRACKET"
            case RBRACKET => "RBRACKET"
            case COLON => "COLON"
            case EQUALS => "EQUALS"
            case COMMA => "COMMA"
            case STRING => "STRING"
            case NUMBER => "NUMBER"
            case BOOLEAN => "BOOLEAN"
            case EOF => "EOF"
        }
    }

    public override operator func ==(another: HoconTokenType): Bool {
        return this.getId() == another.getId()
    }

    public override func toString(): String {
        return this.getId()
    }

}

public struct HoconToken {

    public let kind: HoconTokenType
    public let value: String

    public init(kind: HoconTokenType, value: String) {
        this.kind = kind
        this.value = value
    }

}

public class HoconLexer {

    private var input: Array<UInt8>
    private var pos: Int64 = 0

    public init(source: String) {
        this.input = source.toArray()
    }

    public func nextToken(): HoconToken {
        skipWhitespaceAndComments()

        if (pos >= input.size) { return HoconToken(EOF, "") }

        let ch = input[pos]
        
        match (ch) {
            case 123 => pos++; return HoconToken(LBRACE, "{")
            case 125 => pos++; return HoconToken(RBRACE, "}")
            case 91  => pos++; return HoconToken(LBRACKET, "[")
            case 93  => pos++; return HoconToken(RBRACKET, "]")
            case 58  => pos++; return HoconToken(COLON, ":")
            case 61  => pos++; return HoconToken(EQUALS, "=")
            case 44  => pos++; return HoconToken(COMMA, ",")
            case 34  => return readQuotedString() // '"'
            case _   => return readUnquotedStringOrNumber()
        }
    }

    private func skipWhitespaceAndComments(): Unit {
        while (pos < input.size) {
            let ch = input[pos]
            if (ch == 32 || ch == 9 || ch == 10 || ch == 13) {
                pos++
                continue
            }
            if (ch == 35) {
                skipLine()
                continue
            }
            if (ch == 47 && pos + 1 < input.size && input[pos+1] == 47) {
                skipLine()
                continue
            }
            break
        }
    }

    private func skipLine(): Unit {
        while (pos < input.size && input[pos] != 10) { pos++ }
    }

    private func readQuotedString(): HoconToken {
        pos++
        let sb = StringBuilder()
        while (pos < input.size && input[pos] != 34) {
            sb.append(String.fromUtf8([input[pos]]))
            pos++
        }
        if (pos < input.size) { pos++ }
        return HoconToken(STRING, sb.toString())
    }

    private func readUnquotedStringOrNumber(): HoconToken {
        let sb = StringBuilder()
        while (pos < input.size) {
            let ch = input[pos]
            if (isForbidden(ch)) { break }
            sb.append(String.fromUtf8([ch]))
            pos++
        }
        let s = sb.toString().trimAscii()
        
        if (s == "true" || s == "false") { return HoconToken(BOOLEAN, s) }
        if (canBeNumber(s)) { return HoconToken(NUMBER, s) }
        return HoconToken(STRING, s)
    }

    private func isForbidden(ch: UInt8): Bool {
        return ch == 32 || ch == 10 || ch == 123 || ch == 125 || ch == 91 || 
               ch == 93 || ch == 58 || ch == 61 || ch == 44 || ch == 34 || ch == 35
    }

    private func canBeNumber(s: String): Bool {
        try { 
            Float64.parse(s)
            return true 
        } catch (_) { 
            return false 
        }
    }

}