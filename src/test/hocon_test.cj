package hocon4cj.test

import hocon4cj.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public func testBasicParsing() {
    let input = """
    {
        id: 101,
        name: "Cangjie",
        active: true
    }"""
    
    let parser = HoconParser(input)
    let result = parser.parse()
    
    @Assert(result is HoconObject)
    let obj = result as HoconObject
    @Assert(obj.isSome())
    
    let nameVal = obj.getOrThrow()["name"].getOrThrow() as HoconString
    @Assert(nameVal.isSome())
    @Expect(nameVal.getOrThrow().value, "Cangjie")

    let idVal = obj.getOrThrow()["id"].getOrThrow() as HoconNumber
    @Assert(idVal.isSome())
    @Expect(idVal.getOrThrow().asInt64(), 101)

    println(input.toString())
}