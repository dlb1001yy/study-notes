String 绝对是 Java 中最常用的一个类了，String 类的方法使用率也都非常的高，Java 11 为了更好地处理字符串，引入了几个新的 API：

| 方法名 | 描述 |
| --- | --- |
| `isBlank()` | 检查字符串是否为空或仅包含空白字符 |
| `lines()` | 分割获取字符串流（Stream） |
| `strip()` | 去除字符串首尾的空白字符 |
| `repeat(n)` | 复制字符串 |

> `isBlank()`

用于判断字符串是否为空或者只包含空白字符。

```
"".isBlank();   // true
" ".isBlank();   // true
" \n\t ".isBlank()   // true
"skjava.com".isBlank();  // false

```

该方法是对`isEmpty()`的补充，`isEmpty()` 只能检查字符串长度是否为0，而`isBlank()`则回进一步检查了字符串的内容是否也只包含空白字符。

> `lines()`

该方法返回一个流（Stream），该流由字符串中的行组成，使用行结束符作为分隔符。

```
"死磕 Java\n死磕 Java 新特性\n死磕 Netty".lines().forEach(System.out::println);
// 结果......
死磕 Java
死磕 Java 新特性
死磕 Netty


```

该方法可以处理不同平台上的换行符，无论是`\n`，`\r`还是`\r\n`。

> `strip()`

去除字符串首尾的空白字符。如果字符串中间有空白字符，它们不会被去掉。

```
System.out.println(" 死磕 Java  ".strip());
// 结果......
死磕 Java


```

在原来老的 Java 版本中有一个方法：`trim()`，该方法也可以去掉空格，但是它只能去掉除半角空格。看下面例子

```
// 全角
System.out.println("[" + "　死磕 Java 新特性　".strip() + "]");   //[死磕 Java 新特性]
System.out.println("[" + "　死磕 Java 新特性　".trim() + "]");    //[　死磕 Java 新特性　]

// 半角
System.out.println("[" + " 死磕 Java 新特性 ".strip() + "]");    //[死磕 Java 新特性]
System.out.println("[" + " 死磕 Java 新特性 ".trim() + "]");     //[死磕 Java 新特性]

```

所以：

* `trim()` 只移除ASCII字符集中定义的空白字符。
* `strip()` 移除所有Unicode字符集中定义的空白字符。

strip() 还有两个方法：

* `stripLeading()`：仅移除开头的空白字符。
* `stripTrailing()`：仅移除末尾的空白字符。

这里就不做介绍了。

> `repeat()`

将字符串重复指定的次数，并将这些重复的字符串连接为一个新的字符串。

```
System.out.println("死磕 Java 新特性，".repeat(3));
// 结果......
死磕 Java 新特性，死磕 Java 新特性，死磕 Java 新特性，


```

* 如果传入的次数为0，结果是一个空字符串。
* 如果次数小于0，会抛出`IllegalArgumentException`。

---