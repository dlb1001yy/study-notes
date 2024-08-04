# ES7、ES8

## 一、ES7（ECMAScript 2016）常用新特性

​          ES7的新特性相对较少，主要有以下两个：

### 1.数组方法：Array.prototype.includes()

​         估计各位在项目中常用到这个方法，这个方法用于判断一个数组是否包含一个指定的值，如果包含则返回 true，否则返回 false。这个方法解决了使用 Array.prototype.indexOf() 判断数组是否包含某个元素时，当元素不存在时还需与-1进行比较的问题。

```js
//  includes方法直接判定true和false
let array = [1, 2, 3, 4, 5];
console.log(array.includes(2));  // 输出：true
console.log(array.includes(6));  // 输出：false
         示例中includes()方法可以根据参数直接返回布尔值，对比一下indexOf()方法：

let array = [1, 2, 3, 4, 5];
console.log(array.indexOf(2) !== -1);  // 输出：true
console.log(array.indexOf(6) !== -1);  // 输出：false
```

相对于includes()方法，它多了一步比较运算符，因此在某些情况下的判断，使用includes()方法可能会更直观和简洁。

### 2.指数运算符：**

​      指数运算符（**）：这个运算符用于计算一个数的指数幂，左边是基数，右边是指数。这个很简单，我们直接看示例：

```js
console.log(2 ** 3);  // 输出：8
```

## 二、ES8（ECMAScript 2017）常用新特性

### 1.处理异步操作的新方法：async & await

我们在上一期的ES6中学习的处理异步的方法是Promise，而本次的async和await相比于Promise更加简洁和方便。 

async & await关键词简述：async是一个声明异步函数的关键字。在async关键字之前的函数总是返回一个promise。如果函数内部返回一个非promise值，JavaScript会自动将其包装为已解析的promise。

```js
async function foo() {
  return 1;
}

foo().then(console.log);  // 输出：1
```

await关键字只能在async函数内部使用。它会暂停代码的执行，等待promise的解析，然后返回解析后的值。如果await的是一个非promise值，它会立即返回这个值。

```js
async function foo() {
  const result = await Promise.resolve(1);
  console.log(result);  // 输出：1
}

foo();
```

我们再用同一个请求来比较async & await对比Promise的优势，首先是promise：

```js
function foo() {
  fetch('https://api.example.com/data')
    .then(response => response.json())
    .then(data => console.log(data))
    .catch(error => console.error(error));
}
foo();
```

然后咱们看async & await：

```js
async function foo() {
  const response = await fetch('https://api.example.com/data');
  const data = await response.json();
  console.log(data);
}
foo();
```

从上面的对比中我们发现，async & await可以让异步代码看起来更像同步代码，而提高代码的可读性和简洁性。

### 2.对象方法：Object.values() 和 Object.entries()

这两个方法用于返回对象的值和键值对数组。

```js
const obj = { a: 1, b: 2, c: 3 };
console.log(Object.values(obj));  // 输出：[1, 2, 3]
console.log(Object.entries(obj)); // 输出：[['a', 1], ['b', 2], ['c', 3]]
```

### 3.对象方法：Object.getOwnPropertyDescriptors()

这个方法用于获取一个对象的所有自身属性（非继承属性）的描述符。

```js
const obj = { a: 1 };
console.log(Object.getOwnPropertyDescriptors(obj));
// 输出：{ a: {value: 1, writable: true, enumerable: true, configurable: true} }
```

### 4.字符串方法：String.prototype.padStart() 和 String.prototype.padEnd()

这两个方法用于在字符串的开始或结束处添加填充字符，直到字符串达到指定的长度。

```js
console.log('5'.padStart(2, '0'));  // 输出："05"
console.log('test'.padEnd(6, '!')); // 输出："test!!"
```

### 5.允许在函数参数列表和函数调用中使用尾逗号（trailing commas）

示例：

```js
function foo(a, b, c,) {
  // ...
}
foo(1, 2, 3,);
```

这个特性可能大家不理解它有什么好处，这里给大家枚举一下：

1. 改善版本控制系统的差异输出：当我们在参数列表的末尾添加一个新参数时，如果使用了尾逗号，那么版本控制系统（如 Git）的差异输出只会显示我们添加的那一行，而不会显示我们修改了上一行（添加了一个逗号）。这使得代码的修改记录更加清晰。

2. 简化代码的添加、删除和重新排序：使用尾逗号，我们可以更容易地注释掉某个参数，或者调整参数的顺序，而不必担心处理那个额外的逗号。

3. 向后兼容性：ES8 允许在函数参数列表和函数调用中使用尾逗号，这意味着开发者可以在遵循较旧的 ECMAScript 规范的环境中编写代码，而不必担心因使用了尾逗号而导致的问题。

4. 代码风格统一：在一些其他的地方（如数组字面量、对象字面量等），JavaScript 已经允许使用尾逗号。因此，允许在函数参数列表和函数调用中使用尾逗号，可以使得代码的风格更加统一。


总的来说，虽然使用尾逗号并不会改变代码的功能，但它可以改善代码的可维护性和一致性
