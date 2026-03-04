package hocon4cj

import std.convert.Parsable

public class HoconParser {

    private let lexer: HoconLexer
    private var currentToken: HoconToken

    public init(source: String) {
        this.lexer = HoconLexer(source)
        this.currentToken = lexer.nextToken()
    }

    private func eat(kind: HoconTokenType) {
        if (currentToken.kind == kind) {
            currentToken = lexer.nextToken()
        } else {
            throw Exception("Expected ${kind}, got ${currentToken.kind}")
        }
    }

    public func parse(): HoconValue {
        let root = HoconObject()
        
        if (currentToken.kind == LBRACE) {
            return parseObject()
        }
        
        while (currentToken.kind != EOF) {
            parseEntry(root)
            if (currentToken.kind == COMMA) { eat(COMMA) }
        }
        return root
    }

    private func parseEntry(obj: HoconObject): Unit {
        if (currentToken.kind != STRING) { return }
        
        let key = currentToken.value
        eat(STRING)
        
        var newVal: HoconValue
        
        if (currentToken.kind == LBRACE) {
            newVal = parseObject()
        } else {
            if (currentToken.kind == COLON || currentToken.kind == EQUALS) {
                eat(currentToken.kind)
            }
            newVal = parseValue()
        }
        
        if (obj.fields.contains(key)) {
            let oldVal = obj.fields.get(key).getOrThrow()
            obj.fields[key] = merge(oldVal, newVal)
        } else {
            obj.fields[key] = newVal
        }
    }

    private func parseObject(): HoconObject {
        let obj = HoconObject()
        eat(LBRACE)
        while (currentToken.kind != RBRACE && currentToken.kind != EOF) {
            parseEntry(obj)
            if (currentToken.kind == COMMA) { eat(COMMA) }
        }
        eat(RBRACE)
        return obj
    }

    private func merge(oldV: HoconValue, newV: HoconValue): HoconValue {
        if (oldV is HoconObject) {
            let o = (oldV as HoconObject).getOrThrow()
            if (newV is HoconObject) {
                let n = (newV as HoconObject).getOrThrow()
                for ((k, v) in n.fields) {
                    if (o.fields.contains(k)) {
                        o.fields[k] = merge(o.fields.get(k).getOrThrow(), v)
                    } else {
                        o.fields[k] = v
                    }
                }
                return o
            }
        }
        return newV
    }

    private func parseArray(): HoconArray {
        let arr = HoconArray()
        eat(LBRACKET)
        while (currentToken.kind != RBRACKET && currentToken.kind != EOF) {
            arr.elements.add(parseValue())
            if (currentToken.kind == COMMA) { eat(COMMA) }
        }
        eat(RBRACKET)
        return arr
    }

    private func parseValue(): HoconValue {
        match (currentToken.kind) {
            case LBRACE => return parseObject()
            case LBRACKET => return parseArray()
            case STRING => 
                let v = currentToken.value
                eat(STRING)
                return HoconString(v)
            case NUMBER =>
                let v = Float64.parse(currentToken.value)
                eat(NUMBER)
                return HoconNumber(v)
            case BOOLEAN =>
                let v = (currentToken.value == "true")
                eat(BOOLEAN)
                return HoconBool(v)
            case _ => throw Exception("Unexpected token: ${currentToken.kind} (${currentToken.value})")
        }
    }

}