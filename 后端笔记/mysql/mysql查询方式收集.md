# mysql查询方式收集

## mysql数据字段存储的数据逗号隔开怎样关联查询

如果你的MySQL数据字段中的数据是以逗号分隔的，并且你想要进行关联查询，那么你可以使用`FIND_IN_SET()`函数来匹配这些逗号分隔的值。`FIND_IN_SET()`函数用于查找字符串在逗号分隔的字符串列表中的位置。

例如，假设你有两个表：`users`和`roles`。`users`表有一个字段`role_ids`，它包含一个逗号分隔的角色ID列表，而`roles`表有一个`id`字段。你想要查询所有用户及其相应的角色信息。

`users`表:

| id   | name  | role_ids |
| ---- | ----- | -------- |
| 1    | Alice | 1,2      |
| 2    | Bob   | 2,3      |

`roles`表:

| id   | name  |
| ---- | ----- |
| 1    | Admin |
| 2    | User  |
| 3    | Guest |

你可以使用以下SQL查询来关联这两个表：

```
SELECT     u.id,     u.name,     r.name AS role_nameFROM     users uJOIN     roles rON     FIND_IN_SET(r.id, u.role_ids) > 0;
```

这个查询会返回用户的ID，名称和相应的角色名称。`FIND_IN_SET(r.id, u.role_ids)`会为`users`表中的每个角色ID检查它是否在`role_ids`字段中以逗号分隔的列表中出现，如果出现，则返回角色信息。