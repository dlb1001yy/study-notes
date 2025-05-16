# MySQL5.7递归查询父级方法

## MYSQL5.7使用递归根据子级查询父级

在MySQL 5.7中，由于不支持递归公用表表达式（CTE），可以通过存储过程实现根据子节点查询所有父级节点的需求。以下是具体步骤和示例代码：

### 方法：使用存储过程逐级查询父节点
1. **创建存储过程**：通过循环逐级查询父节点，并将结果存入临时表。
2. **处理循环与终止条件**：确保在父节点为NULL时终止循环，避免无限循环。
3. **返回结果**：按层级排序，得到从根节点到直接父级的路径。

### 示例代码
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childId INT)
BEGIN
    DECLARE currentId INT;
    DECLARE parentId INT;
    DECLARE maxSteps INT DEFAULT 100; -- 防止无限循环
    DECLARE step INT DEFAULT 0;

    -- 创建临时表存储结果
    CREATE TEMPORARY TABLE IF NOT EXISTS temp_tree (
        id INT,
        name VARCHAR(50),
        parent_id INT,
        level INT
    );

    SET currentId = childId;

    -- 循环查询父节点
    WHILE currentId IS NOT NULL AND step < maxSteps DO
        -- 插入当前节点信息
        INSERT INTO temp_tree (id, name, parent_id, level)
        SELECT id, name, parent_id, step
        FROM department
        WHERE id = currentId;

        -- 获取父节点ID
        SELECT parent_id INTO currentId
        FROM department
        WHERE id = currentId;

        SET step = step + 1;
    END WHILE;

    -- 返回结果，按层级降序排列（从根到子）
    SELECT id, name, parent_id
    FROM temp_tree
    ORDER BY level DESC;

    -- 清理临时表
    DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

### 调用存储过程
```sql
CALL GetParentNodes(5); -- 查询子节点ID为5的所有父级
```

### 输出说明
- **结果包含子节点自身**：若需排除子节点，可在插入前增加条件判断。
- **排序方式**：`ORDER BY level DESC` 确保结果从根节点到直接父级排列。

### 注意事项
1. **防止无限循环**：通过`maxSteps`变量限制循环次数，确保异常数据不会导致死循环。
2. **临时表管理**：使用`TEMPORARY TABLE`自动清理，避免残留数据影响后续调用。

通过上述方法，可以在MySQL 5.7中有效实现递归查询父节点的需求。

## 入参是VARCHAR类型，修改上面的存储过程

以下是针对入参为 `VARCHAR` 类型的存储过程修改方案，包括代码调整和关键说明：

---

### **修改后的存储过程代码**
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childId VARCHAR(255))  -- 入参改为 VARCHAR
BEGIN
    DECLARE currentId VARCHAR(255);  -- 当前节点ID类型改为 VARCHAR
    DECLARE parentId VARCHAR(255);   -- 父节点ID类型改为 VARCHAR
    DECLARE maxSteps INT DEFAULT 100; 
    DECLARE step INT DEFAULT 0;

    -- 创建临时表（字段类型需与实际表一致）
    CREATE TEMPORARY TABLE IF NOT EXISTS temp_tree (
        id VARCHAR(255),            -- 修改为 VARCHAR
        name VARCHAR(50),
        parent_id VARCHAR(255),     -- 修改为 VARCHAR
        level INT
    );

    SET currentId = childId;  -- 初始化当前节点

    -- 循环查询父节点
    WHILE currentId IS NOT NULL AND step < maxSteps DO
        -- 插入当前节点信息
        INSERT INTO temp_tree (id, name, parent_id, level)
        SELECT id, name, parent_id, step
        FROM department
        WHERE id = currentId;  -- 直接使用 VARCHAR 匹配

        -- 获取父节点ID
        SELECT parent_id INTO currentId
        FROM department
        WHERE id = currentId;

        SET step = step + 1;
    END WHILE;

    -- 返回结果（按层级降序排列）
    SELECT id, name, parent_id
    FROM temp_tree
    ORDER BY level DESC;

    -- 清理临时表
    DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

---

### **关键修改说明**
1. **入参类型调整**  
   - 将 `childId` 参数从 `INT` 改为 `VARCHAR(255)`，以支持字符串类型的节点ID（如 UUID）。

2. **变量类型同步修改**  
   - `currentId` 和 `parentId` 的声明类型从 `INT` 改为 `VARCHAR(255)`，确保与入参类型一致。

3. **临时表字段类型适配**  
   - 调整 `temp_tree` 表的 `id` 和 `parent_id` 字段为 `VARCHAR(255)`，需与原始表 `department` 的字段类型完全一致，避免类型不匹配错误。

4. **循环终止条件优化**  
   - 如果父节点可能存储空字符串 (`''`) 而非 `NULL`，需调整终止条件：  
     ```sql
     WHILE currentId IS NOT NULL AND currentId != '' AND step < maxSteps DO
     ```

---

### **调用示例**
```sql
CALL GetParentNodes('node_123');  -- 传入字符串类型的子节点ID
```

---

### **注意事项**
1. **字段类型一致性**  
   - 确保 `department` 表的 `id` 和 `parent_id` 字段类型与存储过程中声明的 `VARCHAR` 长度一致（如 `VARCHAR(255)`）。

2. **索引优化**  
   - 如果 `id` 字段是字符串类型，建议为其添加索引以提高查询性能：
     ```sql
     ALTER TABLE department ADD INDEX idx_id (id);
     ```

3. **空值处理**  
   - 如果父节点可能为 `NULL` 或空字符串，需根据实际数据格式调整循环终止逻辑。

---

通过以上调整，存储过程可兼容字符串类型的节点ID，满足递归查询父节点的需求。

## 入参是逗号隔开VARCHAR类型，修改上面的存储过程

以下是针对入参为 **逗号分隔的 `VARCHAR` 类型**（如 `'id1,id2,id3'`）的存储过程修改方案，支持同时查询多个子节点的所有父级节点：

---

### **修改后的存储过程代码**
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childIds VARCHAR(255))  -- 入参为逗号分隔的字符串
BEGIN
    DECLARE currentId VARCHAR(255);
    DECLARE parentId VARCHAR(255);
    DECLARE maxSteps INT DEFAULT 100;
    DECLARE step INT DEFAULT 0;
    DECLARE commaPos INT DEFAULT 0;
    DECLARE currentChildId VARCHAR(255);
    DECLARE remainingIds VARCHAR(255);

    -- 创建临时表存储结果（字段类型需与实际表一致）
    CREATE TEMPORARY TABLE IF NOT EXISTS temp_tree (
        id VARCHAR(255),
        name VARCHAR(50),
        parent_id VARCHAR(255),
        level INT
    );

    -- 初始化待处理的子节点列表
    SET remainingIds = TRIM(childIds);

    -- 循环拆分逗号分隔的字符串
    WHILE LENGTH(remainingIds) > 0 DO
        -- 获取第一个子节点ID
        SET commaPos = LOCATE(',', remainingIds);
        IF commaPos = 0 THEN
            SET currentChildId = TRIM(remainingIds);
            SET remainingIds = '';
        ELSE
            SET currentChildId = TRIM(SUBSTRING(remainingIds, 1, commaPos - 1));
            SET remainingIds = TRIM(SUBSTRING(remainingIds, commaPos + 1));
        END IF;

        -- 初始化当前处理的子节点
        SET currentId = currentChildId;
        SET step = 0;

        -- 递归查询当前子节点的父节点
        WHILE currentId IS NOT NULL AND step < maxSteps DO
            -- 插入当前节点信息
            INSERT INTO temp_tree (id, name, parent_id, level)
            SELECT id, name, parent_id, step
            FROM department
            WHERE id = currentId;

            -- 获取父节点ID
            SELECT parent_id INTO currentId
            FROM department
            WHERE id = currentId;

            SET step = step + 1;
        END WHILE;
    END WHILE;

    -- 返回结果（去重并按层级排序）
    SELECT DISTINCT id, name, parent_id
    FROM temp_tree
    ORDER BY level DESC;

    -- 清理临时表
    DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

---

### **关键修改说明**
1. **支持逗号分隔的输入**  
   - 通过 `LOCATE` 和 `SUBSTRING` 函数拆分逗号分隔的字符串，逐个处理每个子节点。
   - 使用 `TRIM` 确保去除字符串前后的空格。

2. **循环嵌套逻辑**  
   - **外层循环**：遍历所有子节点（如 `'id1,id2,id3'`）。
   - **内层循环**：对每个子节点递归查询其父节点（复用原有逻辑）。

3. **结果去重**  
   - 使用 `SELECT DISTINCT` 避免重复记录（多个子节点可能共享相同的父节点）。

4. **临时表管理**  
   - 所有子节点的查询结果暂存至临时表 `temp_tree`，最终统一返回。

---

### **调用示例**
```sql
CALL GetParentNodes('101, 202, 303');  -- 传入逗号分隔的子节点ID列表
```

---

### **输出示例**
假设 `department` 表数据如下：
| id   | name    | parent_id |
| ---- | ------- | --------- |
| 101  | Node1   | 201       |
| 201  | Parent1 | 301       |
| 301  | Root    | NULL      |
| 202  | Node2   | 302       |
| 302  | Root    | NULL      |

调用 `CALL GetParentNodes('101,202')` 返回：
| id   | name    | parent_id |
| ---- | ------- | --------- |
| 301  | Root    | NULL      |
| 201  | Parent1 | 301       |
| 101  | Node1   | 201       |
| 302  | Root    | NULL      |
| 202  | Node2   | 302       |

---

### **注意事项**
1. **字符串长度限制**  
   - 入参 `childIds` 的长度受 `VARCHAR(255)` 限制，如需更长字符串可改为 `TEXT` 类型。

2. **性能优化**  
   - 如果 `department` 表数据量大，建议为 `id` 和 `parent_id` 字段添加索引：
     ```sql
     ALTER TABLE department ADD INDEX idx_id (id);
     ALTER TABLE department ADD INDEX idx_parent_id (parent_id);
     ```

3. **空值处理**  
   - 如果子节点不存在或父节点为 `NULL`，自动终止内层循环。

4. **防止SQL注入**  
   - 若从外部传入参数，需对输入进行合法性校验，避免恶意拼接字符串。

---

通过以上修改，存储过程可以灵活处理多个子节点的递归父级查询需求，并返回合并后的去重结果。

## 存储过程把id以逗号隔开的形式返回

以下是修改后的存储过程，将查询结果中的 `id` 字段以逗号分隔的字符串形式返回：

---

### **修改后的存储过程代码**
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childIds VARCHAR(255))
BEGIN
    DECLARE currentId VARCHAR(255);
    DECLARE parentId VARCHAR(255);
    DECLARE maxSteps INT DEFAULT 100;
    DECLARE step INT DEFAULT 0;
    DECLARE commaPos INT DEFAULT 0;
    DECLARE currentChildId VARCHAR(255);
    DECLARE remainingIds VARCHAR(255);

    -- 创建临时表存储结果
    CREATE TEMPORARY TABLE IF NOT EXISTS temp_tree (
        id VARCHAR(255),
        name VARCHAR(50),
        parent_id VARCHAR(255),
        level INT
    );

    -- 处理逗号分隔的输入
    SET remainingIds = TRIM(childIds);

    -- 遍历所有子节点
    WHILE LENGTH(remainingIds) > 0 DO
        SET commaPos = LOCATE(',', remainingIds);
        IF commaPos = 0 THEN
            SET currentChildId = TRIM(remainingIds);
            SET remainingIds = '';
        ELSE
            SET currentChildId = TRIM(SUBSTRING(remainingIds, 1, commaPos - 1));
            SET remainingIds = TRIM(SUBSTRING(remainingIds, commaPos + 1));
        END IF;

        -- 递归查询每个子节点的父级
        SET currentId = currentChildId;
        SET step = 0;
        WHILE currentId IS NOT NULL AND step < maxSteps DO
            INSERT INTO temp_tree (id, name, parent_id, level)
            SELECT id, name, parent_id, step
            FROM department
            WHERE id = currentId;

            SELECT parent_id INTO currentId
            FROM department
            WHERE id = currentId;

            SET step = step + 1;
        END WHILE;
    END WHILE;

    -- 返回逗号分隔的ID字符串（按层级从根到子排序）
    SELECT GROUP_CONCAT(DISTINCT id ORDER BY level DESC SEPARATOR ',') AS combined_ids
    FROM temp_tree;

    -- 清理临时表
    DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

---

### **关键修改说明**
1. **结果合并为逗号分隔字符串**  
   - 使用 `GROUP_CONCAT` 函数将临时表中的 `id` 字段合并为逗号分隔的字符串。
   - `DISTINCT` 关键字确保结果去重。
   - `ORDER BY level DESC` 保证从根节点到子节点的顺序（如 `'root_id,parent_id,child_id'`）。

2. **调用示例与输出**  
   ```sql
   CALL GetParentNodes('101, 202');
   ```
   **输出**（假设层级为 `301 → 201 → 101` 和 `302 → 202`）：
   ```
   +---------------------+
   | combined_ids        |
   +---------------------+
   | 301,201,101,302,202|
   +---------------------+
   ```

---

### **注意事项**
1. **字段顺序控制**  
   - 通过 `ORDER BY level DESC` 确保根节点在前、子节点在后。若需要子节点在前，可改为 `ORDER BY level ASC`。

2. **字符串长度限制**  
   - `GROUP_CONCAT` 默认最大长度为 1024 字节。若结果可能超长，需提前调整设置：
     ```sql
     SET SESSION group_concat_max_len = 1000000;  -- 扩大为1MB
     ```

3. **性能优化**  
   - 确保 `department` 表的 `id` 和 `parent_id` 字段有索引，以加速递归查询。

---

### **扩展场景**
如果希望同时返回多列合并结果（如 `id` 和 `name` 组合），可调整 `GROUP_CONCAT` 表达式：
```sql
SELECT 
    GROUP_CONCAT(DISTINCT id ORDER BY level DESC SEPARATOR ',') AS ids,
    GROUP_CONCAT(DISTINCT name ORDER BY level DESC SEPARATOR ',') AS names
FROM temp_tree;
```

---

通过上述修改，存储过程将以简洁的逗号分隔字符串形式返回所有父级和子级ID，适用于接口传参或日志记录等场景。

## 函数返回的结果作为查询条件

在 MySQL 中，若要将存储过程返回的逗号分隔字符串作为查询条件，可以通过以下两种方法实现：

---

### **方法一：使用 `FIND_IN_SET` 直接匹配**
#### **步骤说明**
1. **修改存储过程**：将结果保存到用户变量（如 `@combined_ids`）。
2. **调用存储过程**并捕获结果到变量。
3. **在查询中使用 `FIND_IN_SET`** 匹配字段。

#### **修改后的存储过程代码**
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childIds VARCHAR(255))
BEGIN
    -- ... 原有逻辑（创建临时表、遍历子节点等） ...

    -- 将结果存入用户变量
    SELECT GROUP_CONCAT(DISTINCT id ORDER BY level DESC SEPARATOR ',') INTO @combined_ids
    FROM temp_tree;

    -- 清理临时表
    DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

#### **调用与查询示例**
```sql
-- 1. 调用存储过程，结果存入变量 @combined_ids
CALL GetParentNodes('101,202');

-- 2. 使用变量作为查询条件
SELECT * 
FROM another_table 
WHERE FIND_IN_SET(id, @combined_ids) > 0;
```

#### **输出示例**
```sql
+------+------------+
| id   | data       |
+------+------------+
| 101  | ...        |
| 201  | ...        |
| 301  | ...        |
| 202  | ...        |
+------+------------+
```

#### **注意事项**
- **性能问题**：`FIND_IN_SET` 会对每条记录进行全字符串扫描，数据量大时效率较低。
- **变量作用域**：`@combined_ids` 是会话级变量，仅在当前连接有效。

---

### **方法二：动态生成 SQL 语句**
#### **步骤说明**
1. **捕获逗号分隔结果到变量**。
2. **拼接动态 SQL** 并执行。

#### **调用与查询示例**
```sql
-- 1. 调用存储过程，结果存入变量 @combined_ids
CALL GetParentNodes('101,202');

-- 2. 动态生成 SQL 并执行
SET @sql = CONCAT('SELECT * FROM another_table WHERE id IN (', @combined_ids, ')');
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
```

#### **动态 SQL 输出**
```sql
+------+------------+
| id   | data       |
+------+------------+
| 101  | ...        |
| 201  | ...        |
| 301  | ...        |
| 202  | ...        |
+------+------------+
```

#### **注意事项**
- **SQL 注入风险**：若 `@combined_ids` 含用户输入，需严格校验。
- **长度限制**：默认 `group_concat_max_len` 为 1024 字节，需调整：
  ```sql
  SET SESSION group_concat_max_len = 1000000; -- 扩大为 1MB
  ```

---

### **方法三：直接返回临时表（推荐）**
#### **修改存储过程**
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childIds VARCHAR(255))
BEGIN
    -- ... 原有逻辑（创建临时表、遍历子节点等） ...

    -- 返回临时表（不清理）
    SELECT DISTINCT id FROM temp_tree;

    -- 注释清理语句，保留临时表
    -- DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

#### **调用与查询示例**
```sql
-- 1. 调用存储过程，生成临时表
CALL GetParentNodes('101,202');

-- 2. 直接使用临时表作为子查询
SELECT * 
FROM another_table 
WHERE id IN (SELECT id FROM temp_tree);
```

#### **优点**
- **高效**：利用临时表索引（如有）加速查询。
- **兼容性**：无需处理字符串转换。

---

### **总结**
| 方法          | 场景               | 优点               | 缺点                     |
| ------------- | ------------------ | ------------------ | ------------------------ |
| `FIND_IN_SET` | 简单查询、数据量小 | 代码简单           | 性能差                   |
| 动态 SQL      | 灵活拼接复杂条件   | 直接生成 `IN` 子句 | 注入风险、需处理长度限制 |
| 临时表        | 高频调用、大数据量 | 高性能、兼容性高   | 需管理临时表生命周期     |

根据实际需求选择最适合的方案。

## 存储过程的入参VARCHAR类型不够用

以下是针对存储过程入参类型 **`VARCHAR` 长度不足**的解决方案，通过调整参数类型和优化处理逻辑，支持更长的输入字符串：

---

### **问题分析**
当入参为逗号分隔的字符串时，`VARCHAR(255)` 可能无法容纳超长输入（如数百个ID）。MySQL中 `VARCHAR` 最大长度为 `65535` 字节，但实际需根据需求调整。以下是优化方案：

---

### **方案一：将入参类型改为 `TEXT`**
#### **修改后的存储过程代码**
```sql
DELIMITER //

CREATE PROCEDURE GetParentNodes(IN childIds TEXT)  -- 入参类型改为 TEXT
BEGIN
    DECLARE currentId VARCHAR(255);
    DECLARE parentId VARCHAR(255);
    DECLARE maxSteps INT DEFAULT 100;
    DECLARE step INT DEFAULT 0;
    DECLARE commaPos INT DEFAULT 0;
    DECLARE currentChildId VARCHAR(255);
    DECLARE remainingIds TEXT;  -- 内部变量类型同步为 TEXT

    -- 创建临时表（字段类型需与实际表一致）
    CREATE TEMPORARY TABLE IF NOT EXISTS temp_tree (
        id VARCHAR(255),
        name VARCHAR(50),
        parent_id VARCHAR(255),
        level INT
    );

    -- 初始化待处理的子节点列表
    SET remainingIds = TRIM(childIds);

    -- 循环拆分逗号分隔的字符串
    WHILE LENGTH(remainingIds) > 0 DO
        SET commaPos = LOCATE(',', remainingIds);
        IF commaPos = 0 THEN
            SET currentChildId = TRIM(remainingIds);
            SET remainingIds = '';
        ELSE
            SET currentChildId = TRIM(SUBSTRING(remainingIds, 1, commaPos - 1));
            SET remainingIds = TRIM(SUBSTRING(remainingIds, commaPos + 1));
        END IF;

        -- 递归查询当前子节点的父节点
        SET currentId = currentChildId;
        SET step = 0;
        WHILE currentId IS NOT NULL AND step < maxSteps DO
            INSERT INTO temp_tree (id, name, parent_id, level)
            SELECT id, name, parent_id, step
            FROM department
            WHERE id = currentId;

            SELECT parent_id INTO currentId
            FROM department
            WHERE id = currentId;

            SET step = step + 1;
        END WHILE;
    END WHILE;

    -- 返回逗号分隔的ID字符串
    SELECT GROUP_CONCAT(DISTINCT id ORDER BY level DESC SEPARATOR ',') AS combined_ids
    FROM temp_tree;

    -- 清理临时表
    DROP TEMPORARY TABLE IF EXISTS temp_tree;
END //

DELIMITER ;
```

#### **调用示例**
```sql
-- 传入超长逗号分隔字符串（如 1000 个ID）
CALL GetParentNodes('id1,id2,id3,...,id1000');
```

---

### **方案二：使用 `LONGTEXT` 类型（支持更大输入）**
若仍可能超出 `TEXT` 类型限制（最大 64KB），可改用 `LONGTEXT`（最大 4GB）：
```sql
CREATE PROCEDURE GetParentNodes(IN childIds LONGTEXT)  -- 入参类型改为 LONGTEXT
BEGIN
    -- ... 内部逻辑与方案一相同 ...
END //
```

---

### **优化拆分逻辑（提升性能）**
对于超长字符串，使用 `SUBSTRING_INDEX` 优化拆分效率：
```sql
-- 替换原有拆分逻辑
WHILE LENGTH(remainingIds) > 0 DO
    -- 获取第一个子节点ID
    SET currentChildId = TRIM(SUBSTRING_INDEX(remainingIds, ',', 1));
    SET remainingIds = TRIM(SUBSTRING(remainingIds, LENGTH(currentChildId) + 2));

    -- 处理空字符串情况
    IF currentChildId = '' THEN
        SET remainingIds = '';
    ELSE
        -- 递归查询逻辑（保持不变）
    END IF;
END WHILE;
```

---

### **注意事项**
1. **输入合法性校验**  
   - 若参数来自外部输入，需校验格式（如是否为合法ID列表），避免恶意输入。

2. **内存与性能**  
   - 超长字符串处理会消耗更多内存，需确保 MySQL 配置（如 `max_allowed_packet`）足够：
     ```sql
     SET GLOBAL max_allowed_packet = 1024*1024*64;  -- 调整为 64MB
     ```

3. **结果长度限制**  
   - `GROUP_CONCAT` 默认返回 1024 字节，需调整：
     ```sql
     SET SESSION group_concat_max_len = 1000000;  -- 扩大为 1MB
     ```

4. **索引优化**  
   - 确保 `department` 表的 `id` 和 `parent_id` 字段有索引：
     ```sql
     ALTER TABLE department ADD INDEX idx_id (id);
     ALTER TABLE department ADD INDEX idx_parent_id (parent_id);
     ```

---

### **扩展场景：分批次处理超长输入**
若输入字符串过长（如超过 1MB），可分批处理避免内存溢出：
```sql
-- 示例伪代码（需根据实际表结构实现）
SET batchSize = 100;  -- 每批处理 100 个ID
WHILE LENGTH(remainingIds) > 0 DO
    -- 提取前 batchSize 个ID
    SET currentBatch = TRIM(SUBSTRING_INDEX(remainingIds, ',', batchSize));
    SET remainingIds = TRIM(SUBSTRING(remainingIds, LENGTH(currentBatch) + 2));

    -- 调用存储过程处理当前批次
    CALL ProcessBatch(currentBatch);
END WHILE;
```

---

### **总结**
| 参数类型     | 最大支持长度 | 适用场景              |
| ------------ | ------------ | --------------------- |
| `VARCHAR(N)` | 65535 字节   | 短字符串（N ≤ 65535） |
| `TEXT`       | 64KB         | 中等长度字符串        |
| `LONGTEXT`   | 4GB          | 超长字符串（如日志）  |

通过调整参数类型和优化拆分逻辑，可有效支持超长输入字符串的递归查询需求。