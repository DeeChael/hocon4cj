# hocon4cj

使用仓颉编程语言编写的 Hocon 解析库。

## 使用教程

### 基础解析
你可以将 HOCON 字符串解析为内存中的 HoconValue 树状结构。支持裸对象（无根花括号）和带注释的内容。
```cangjie
let input = """
// 服务器配置
server {
    host = localhost
    port = 8080
}
database: {
    enabled: true
}
"""

let parser = HoconParser(input)
let root = parser.parse() as HoconObject

// 访问数据
let server = root.getOrThrow()["server"].getOrThrow() as HoconObject
let port = (server.getOrThrow()["port"].getOrThrow() as HoconNumber).getOrThrow().asInt64()

println("Port is: ${port}") // 输出: Port is: 8080
```
### 序列化
使用 HoconSerializer 可以将 HoconValue 对象转换回字符串。

#### 默认紧凑模式
默认情况下，序列化器会尽可能省略引号并压缩空间。
```cangjie
let serializer = HoconSerializer.default()
let output = serializer.serialize(root)
// 输出: {server:{host:localhost, port:8080}, database:{enabled:true}}
```

#### 美观打印与强制引号
通过配置参数，可以生成易于阅读的配置文件。
```cangjie
let serializer = HoconSerializer.builder() // 新建构造器
                        .enableForceQuoted() // 所有 Key 和 String 均带引号
                        .prettyPrint() // 自动换行与缩进
                        .indentSize(2) // 缩进空格数
                        .build() // 创建序列化器
println(serializer.serialize(root))
```
输出结果应为
```hocon
{
  "server": {
    "host": "localhost",
    "port": 8080
  },
  "database": {
    "enabled": true
  }
}
```