Optional 是在 Java 8 中引入用于处理可能为`null`的对象。它提供了一种更优雅的方法来减少`NullPointerException`的可能性。为了我们能够方便地使用 Optional，Java 11 对它进行了增强，主要是新增了一个 API：

| 方法 | 描述 |
| --- | --- |
| `isEmpty()` | 判断容器是否为空，如果包含的值不存在，则返回 true。 |

> `isEmpty()`

如果 Optional 对象为空，`isEmpty()` 返回 true，它是 `isPresent()` 的对立面。

```
Optional<String> optional = Optional.empty();
if (optional.isEmpty()) {
    System.out.println("Optional is empty");
}

```

当我们需要检查 Optional 是否不包含任何值时，这个方法是非常有用的。它提供了一种更直观的方式来表达这个检查，特别是在不包含值的情况需要特别处理时。

---