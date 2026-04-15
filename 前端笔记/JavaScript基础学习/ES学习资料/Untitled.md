ES14，也就是 ECMAScript 2023，在2023年6月正式发布。这个版本带来了一系列非常实用的新特性，特别是在数组的不可变操作和查找方面，让代码编写更加简洁和安全。

以下是 ES14 的主要新特性：

### 🔍 从后往前查找数组元素

ES14 引入了两个新方法，让你可以方便地从数组末尾开始查找元素，而无需先反转数组。

- **`Array.prototype.findLast()`**
  从数组末尾开始查找，返回第一个满足条件的元素。

  ```javascript
  const numbers = ;
  const lastEven = numbers.findLast(num => num % 2 === 0);
  console.log(lastEven); // 输出: 4 (最后一个偶数)
  ```

- **`Array.prototype.findLastIndex()`**
  从数组末尾开始查找，返回第一个满足条件的元素的索引。

  ```javascript
  const numbers = ;
  const lastEvenIndex = numbers.findLastIndex(num => num % 2 === 0);
  console.log(lastEvenIndex); // 输出: 5 (最后一个偶数4的索引)
  ```

### 🛡️ 不可变的数组方法

这是 ES14 的一大亮点。它引入了一组新方法，这些方法在操作数组时**不会修改原数组**，而是返回一个新数组。这遵循了不可变数据的原则，有助于写出更可预测、更安全的代码。

- **`toReversed()`**
  返回一个元素顺序被反转的新数组，原数组保持不变。

  ```javascript
  const arr = ;
  const newArr = arr.toReversed(); // 
  console.log(arr); //  (原数组未变)
  ```

- **`toSorted(compareFn)`**
  返回一个经过排序的新数组，原数组保持不变。可以接收一个比较函数。

  ```javascript
  const arr = ;
  const newArr = arr.toSorted(); // 
  console.log(arr); //  (原数组未变)
  ```

- **`toSpliced(start, deleteCount, ...items)`**
  返回一个通过删除或替换部分元素后得到的新数组，原数组保持不变。它的参数和 `splice()` 方法类似。

  ```javascript
  const arr = ;
  const newArr = arr.toSpliced(1, 2, 'a'); // [1, 'a', 4]
  console.log(arr); //  (原数组未变)
  ```

- **`with(index, value)`**
  返回一个新数组，其中指定索引位置的元素被替换为新值，原数组保持不变。

  ```javascript
  const arr = ;
  const newArr = arr.with(1, 'b'); // [1, 'b', 3]
  console.log(arr); //  (原数组未变)
  ```

### 🛠️ 其他特性

- **Hashbang 语法支持**
  允许在 JavaScript 文件的第一行使用 `#!` (称为 Hashbang 或 Shebang) 来指定执行该脚本的解释器路径。这对于将 JS 文件作为可执行脚本在命令行中运行非常方便。

  ```javascript
  #!/usr/bin/env node
  console.log('Hello from a script!');
  ```

- **允许 `Symbol` 作为 `WeakMap` 的键**
  在此之前，`WeakMap` 的键只能是对象。ES14 放宽了这一限制，现在 `Symbol` 也可以作为 `WeakMap` 的键。