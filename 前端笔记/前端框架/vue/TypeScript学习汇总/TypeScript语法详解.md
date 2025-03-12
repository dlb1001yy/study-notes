# TypeScript 语法详解

TypeScript 是一种由微软开发的开源编程语言，它是 JavaScript 的超集，添加了静态类型系统和其他增强功能。它的设计目标是使开发者能够编写更安全、更可维护的代码，同时保持与 JavaScript 的兼容性。本文将详细讲解 TypeScript 的核心语法特性，帮助你全面掌握这门语言。

---

## 1. TypeScript 简介

TypeScript 是 JavaScript 的超集，任何合法的 JavaScript 代码都是有效的 TypeScript 代码。它通过引入静态类型系统，在编译时帮助开发者捕获潜在错误，从而提升代码的可读性和可维护性。TypeScript 代码最终会被编译为 JavaScript，以便在浏览器或 Node.js 环境中运行。

---

## 2. 基本类型

TypeScript 支持多种基本类型，并允许通过类型注解明确指定变量的类型。以下是常见的基本类型：

- **`number`**：表示数字，例如 `42` 或 `3.14`。
- **`string`**：表示文本，例如 `'hello'`。
- **`boolean`**：表示真假值，例如 `true` 或 `false`。
- **`null`** 和 **`undefined`**：分别表示空值和未定义。
- **`symbol`**：表示唯一且不可变的值。
- **`bigint`**：表示大整数，例如 `100n`。

类型注解的语法如下：

```typescript
let age: number = 25;
let name: string = 'Alice';
let isStudent: boolean = false;
```

---

## 3. 数组和元组

### 数组
TypeScript 允许定义特定类型的数组，有两种等价的语法：

```typescript
let list: number[] = [1, 2, 3];  // 推荐
let names: Array<string> = ['Alice', 'Bob'];
```

### 元组
元组是一种特殊的数组，允许定义固定数量和类型的元素：

```typescript
let tuple: [string, number] = ['hello', 10];
```

元组的类型和顺序是固定的，例如 `tuple[0]` 必须是 `string`，`tuple[1]` 必须是 `number`。

---

## 4. 接口（Interfaces）

接口用于描述对象的形状，定义对象的属性和方法。例如：

```typescript
interface Person {
  name: string;
  age: number;
}

let user: Person = { name: 'Alice', age: 30 };
```

### 可选属性和只读属性
接口支持可选属性（用 `?` 表示）和只读属性（用 `readonly` 表示）：

```typescript
interface Person {
  name: string;
  age?: number;         // 可选属性
  readonly id: number;  // 只读属性
}
```

---

## 5. 类（Classes）

TypeScript 中的类支持面向对象编程特性，包括属性、方法、构造函数和继承。

### 基本语法
```typescript
class Animal {
  name: string;

  constructor(name: string) {
    this.name = name;
  }

  move(distance: number): void {
    console.log(`${this.name} moved ${distance}m.`);
  }
}
```

### 访问修饰符
- **`public`**：默认，属性或方法可被外部访问。
- **`private`**：仅在类内部可访问。
- **`protected`**：在类及其子类中可访问。

### 继承
使用 `extends` 实现继承：

```typescript
class Dog extends Animal {
  bark(): void {
    console.log('Woof!');
  }
}

let dog = new Dog('Max');
dog.move(10);  // Max moved 10m.
dog.bark();    // Woof!
```

---

## 6. 函数

TypeScript 中的函数可以为参数和返回值指定类型。

### 基本语法
```typescript
function add(x: number, y: number): number {
  return x + y;
}
```

### 可选参数和默认参数
- 可选参数使用 `?` 表示。
- 默认参数直接赋值。

```typescript
function greet(name: string, greeting: string = 'Hello'): string {
  return `${greeting}, ${name}`;
}
```

### 函数重载
允许为同一个函数定义多个类型签名：

```typescript
function padLeft(value: string, padding: number): string;
function padLeft(value: string, padding: string): string;
function padLeft(value: string, padding: any): string {
  if (typeof padding === 'number') {
    return `${Array(padding + 1).join(' ')}${value}`;
  }
  return padding + value;
}
```

---

## 7. 泛型（Generics）

泛型允许创建适用于多种类型的可重用组件。

### 泛型函数
```typescript
function identity<T>(arg: T): T {
  return arg;
}

let output1 = identity<string>('hello');  // 类型明确指定为 string
let output2 = identity(42);               // 类型推断为 number
```

### 泛型接口和类
```typescript
interface GenericIdentityFn<T> {
  (arg: T): T;
}

class GenericNumber<T> {
  zeroValue: T;
  add: (x: T, y: T) => T;

  constructor(zeroValue: T, addFn: (x: T, y: T) => T) {
    this.zeroValue = zeroValue;
    this.add = addFn;
  }
}
```

---

## 8. 枚举（Enums）

枚举用于定义一组命名的常量。

### 数字枚举
```typescript
enum Direction {
  Up,    // 0
  Down,  // 1
  Left,  // 2
  Right  // 3
}

let dir: Direction = Direction.Up;  // 0
```

### 字符串枚举
```typescript
enum Color {
  Red = 'RED',
  Green = 'GREEN',
  Blue = 'BLUE'
}

let c: Color = Color.Red;  // 'RED'
```

---

## 9. 类型推断和类型兼容性

### 类型推断
TypeScript 能自动推断变量类型：

```typescript
let x = 3;  // 推断为 number
```

### 类型兼容性
TypeScript 使用结构化类型系统，只要两个类型结构相同，它们就是兼容的。例如：

```typescript
interface Named {
  name: string;
}

let x: Named = { name: 'Alice', age: 30 };  // 兼容，因包含 name
```

---

## 10. 高级类型

### 联合类型
表示一个值可以是多种类型之一：

```typescript
let value: string | number;
value = 'hello';
value = 42;
```

### 交叉类型
将多个类型合并为一个类型：

```typescript
type A = { a: number };
type B = { b: string };
type C = A & B;  // { a: number; b: string }
```

### 类型别名
为类型创建新名称：

```typescript
type StringOrNumber = string | number;
let val: StringOrNumber = 'test';
```

### 类型操作符
- **`keyof`**：获取类型的键名。
- **`typeof`**：获取值的类型。

```typescript
interface Person {
  name: string;
  age: number;
}
type PersonKeys = keyof Person;  // 'name' | 'age'
```

---

## 11. 模块和命名空间

### 模块
使用 `import` 和 `export` 组织代码：

```typescript
// math.ts
export function add(x: number, y: number): number {
  return x + y;
}

// main.ts
import { add } from './math';
console.log(add(2, 3));  // 5
```

### 命名空间
使用 `namespace` 避免命名冲突：

```typescript
namespace Utils {
  export function log(message: string): void {
    console.log(message);
  }
}

Utils.log('Hello');  // Hello
```

---

## 12. 装饰器（Decorators）

装饰器是一种元编程工具，用于修改类、方法或属性的行为（需启用实验性支持）。

### 示例
```typescript
function sealed(target: any) {
  Object.seal(target);
  Object.seal(target.prototype);
}

@sealed
class Greeter {
  greeting: string;
  constructor(message: string) {
    this.greeting = message;
  }
  greet() {
    return 'Hello, ' + this.greeting;
  }
}
```

---

## 13. 与 JavaScript 的互操作

TypeScript 可以无缝使用现有 JavaScript 代码。通过声明文件（`.d.ts`），可以为 JavaScript 库提供类型信息。例如：

```typescript
declare function fetch(url: string): Promise<any>;
```

---

## 总结

TypeScript 通过静态类型、面向对象特性、泛型、模块化等功能，大幅提升了 JavaScript 的开发体验和代码质量。掌握这些语法特性，能帮助你编写更安全、可维护的代码。希望这篇详解为你提供了扎实的基础，助你在 TypeScript 开发中更进一步！