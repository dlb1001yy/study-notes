# java8 List<Map<String, String>>排序

在Java 8中，如果你有一个`List<Map<String, String>>`并且想要对其进行排序，你可以使用`Collections.sort()`方法结合一个自定义的`Comparator`，或者使用Java 8引入的`List.sort()`方法配合Lambda表达式。这里我将展示两种方式来实现这个目标。

### 方法1：使用`Collections.sort()`和自定义`Comparator`

假设你有一个`List<Map<String, String>>`，并且你想根据每个Map中的某个特定的键（比如键为"key"）的值进行排序。

```java
import java.util.*;
 
public class SortExample {
    public static void main(String[] args) {
        List<Map<String, String>> list = new ArrayList<>();
        Map<String, String> map1 = new HashMap<>();
        map1.put("key", "b");
        Map<String, String> map2 = new HashMap<>();
        map2.put("key", "a");
        Map<String, String> map3 = new HashMap<>();
        map3.put("key", "c");
        list.add(map1);
        list.add(map2);
        list.add(map3);
 
        // 使用Collections.sort()和自定义Comparator
        Collections.sort(list, new Comparator<Map<String, String>>() {
            @Override
            public int compare(Map<String, String> m1, Map<String, String> m2) {
                return m1.get("key").compareTo(m2.get("key"));
            }
        });
 
        // 打印排序后的列表
        for (Map<String, String> map : list) {
            System.out.println(map);
        }
    }
}
```

### 方法2：使用Java 8的`List.sort()`和Lambda表达式

Java 8引入了`List.sort()`方法和Lambda表达式，这使得代码更加简洁。

```java
import java.util.*;
import java.util.stream.Collectors;
 
public class SortExample {
    public static void main(String[] args) {
        List<Map<String, String>> list = new ArrayList<>();
        Map<String, String> map1 = new HashMap<>();
        map1.put("key", "b");
        Map<String, String> map2 = new HashMap<>();
        map2.put("key", "a");
        Map<String, String> map3 = new HashMap<>();
        map3.put("key", "c");
        list.add(map1);
        list.add(map2);
        list.add(map3);
 
        // 使用List.sort()和Lambda表达式
        list.sort((m1, m2) -> m1.get("key").compareTo(m2.get("key")));
 
        // 打印排序后的列表
        for (Map<String, String> map : list) {
            System.out.println(map);
        }
    }
}
```

### 方法3：使用`stream().sorted()`和Collectors.toCollection()

如果你更喜欢使用流（Stream），你可以这样做：

```java
import java.util.*;
import java.util.stream.Collectors;
 
public class SortExample {
    public static void main(String[] args) {
        List<Map<String, String>> list = new ArrayList<>();
        Map<String, String> map1 = new HashMap<>();
        map1.put("key", "b");
        Map<String, String> map2 = new HashMap<>();
        map2.put("key", "a");
        Map<String, String> map3 = new HashMap<>();
        map3.put("key", "c");
        list.add(map1);
        list.add(map2);
        list.add(map3);
 
        // 使用stream().sorted()和Collectors.toCollection()
        List<Map<String, String>> sortedList = list.stream()
                                                   .sorted(Comparator.comparing(m -> m.get("key")))
                                                   .collect(Collectors.toList());
 
        // 打印排序后的列表
        for (Map<String, String> map : sortedList) {
            System.out.println(map);
        }
    }
}
```

以上方法都可以根据你的需求对`List<Map<String, String>>`进行排序。选择哪一种取决于你的个人偏好和具体场景。