# JavaScript学习总结一

## 数组互转json

```javascript
// 定义一个数组
let array = [1, 2, 3];
 
// 将数组转换为JSON字符串
let jsonStringFromArray = JSON.stringify(array);
 
// 打印JSON字符串
console.log(jsonStringFromArray); // 输出: "[1,2,3]"
 
// 将JSON字符串转换回数组
let arrayFromJsonString = JSON.parse(jsonStringFromArray);
 
// 打印转换后的数组
console.log(arrayFromJsonString); // 输出: [1, 2, 3]
```

在这个例子中，`JSON.stringify()`用于将数组转换为JSON字符串，而`JSON.parse()`用于将JSON字符串转换回数组。这是实现数组与JSON字符串互相转换的基本方法。

## 数组处理之间的区别

###  一、filter

> 数组的过滤或筛选功能，根据筛选条件返回一个包含符合条件元素的新数组，不影响原数组，筛选条件写在一个函数中

示例：

#### 1.创建一个数组，判断数组中是否存在某个值

```javascript
const array=[
  {id:1,name:'javascript',date:'2021-06-01'},
   {id:2,name:'css',date:'2021-06-01'},
   {id:3,name:'vuejs',date:'2021-06-01'}
]
const newArray=array.filter(item=>item.id==3);
console.log(newArray); // [{id:3,name:"vuejs",date:"2021-06-01"}]
```

#### 2.也可通过上面的方法过滤掉id!=3的项

```javascript
const array=[
  {id:1,name:'javascript',date:'2021-06-01'},
   {id:2,name:'css',date:'2021-06-01'},
   {id:3,name:'vuejs',date:'2021-06-01'}
]
const newArray=array.filter(item=>item.id!=3);
console.log(newArray);
// 输出结果为：
// [
//  {id:3,name:"vuejs",date:"2021-06-01"},
//  {id:3,name:"vuejs",date:"2021-06-01"}
// ]
```

#### 3.去掉空数组空字符串、undefined、null

```javascript
// 去空字符串*
const array=['A','B','','D','','F']
const newArray=array.filter(item=>item);
console.log(newArray); //["A","B","D","F"]
// 去 undefined*
const array=['a','b','c','d',undefined,'f','g',undefined,'i']
const newArray=array.filter(item=>item);
console.log(newArray); //["a","b","c","d","f","g","i"]
// 去 null*
const array=[1,2,3,4,null,6,7,null,9]
const newArray=array.filter(item=>item);
console.log(newArray); //[1,2,3,4,6,7,9]
```

#### 4.**去掉数组中不符合项**

```javascript
var array = [20,80,50,96,40]
var newArray = array.filter(item => item>40)  
console.log(newArray); //[80,50,96]1.2.3.
```

#### 5.**过滤不符合项**

```javascript
var array = ['20','60','33','77','42']
var newArray = array.filter(item => item.indexOf('2')<0) 
console.log(newArray); //["60","33","77"]1.2.3.
```

#### 6.数组去重

```javascript
var arr = [1, 2, 2, 3, 4, 5, 5, 6, 7, 7,8,8,0,8,6,3,4,56,2];
var arr2 = arr.filter((x, index,self)=>self.indexOf(x)===index)  
console.log(arr2); //[1, 2, 3, 4, 5, 6, 7, 8, 0, 56]1.2.3.
```

#### 7.数组去重es6

```javascript
var arr=[1,2,1,'1',null,null,undefined,undefined,NaN,NaN]
let res=Array.from(new Set(arr));//{1,2,"1",null,undefined,NaN}
//or
let newarr=[...new Set(arr)]
```

### 二、 find 和 findIndex

#### find

数组实例的find方法，用于找出第一个符合条件的数组成员。它的参数是一个回调函数，所有数组成员依次执行该回调函数，直到找出第一个返回值为true的成员，然后返回该成员。如果没有符合条件的成员，则返回undefined。

```javascript
var array = ['60','33','77','20','42']
var newArray = array.find(item => item<40) 
console.log(newArray); //331.2.3.
```

find方法的回调函数可以接受三个参数，依次为当前的值、当前的位置和原数组。

```javascript
[1, 5, 10, 15].find(function(value, index, arr) {
  return value > 9;
}) // 101.2.3.
```

#### findIndex

> 数组实例的findIndex方法的用法与find方法非常类似，返回第一个符合条件的数组成员的位置，如果所有成员都不符合条件，则返回-1。

```javascript
[1, 5, 10, 15].findIndex(function(value, index, arr) {
  return value > 9;
}) // 21.2.3.
```

> 这两个方法都可以接受第二个参数，用来绑定回调函数的this对象。
> find函数接收了第二个参数person对象，回调函数中的this对象指向person对象。

```javascript
function f(v){
  return v > this.age;
}
let person = {name: 'John', age: 20};
[10, 12, 26, 15].find(f, person);    // 261.2.3.4.5.
```

> 另外，这两个方法都可以发现NaN，弥补了数组的indexOf方法的不足。
> indexOf方法无法识别数组的NaN成员，但是findIndex方法可以借助Object.is方法做到。

```javascript
[NaN].indexOf(NaN)
// -1
[NaN].findIndex(y => Object.is(NaN, y))
// 0
```

### 三、 map

map方法：可以简单的理解为映射

```javascript
var arr=[1,2,3,4]; 
 console.log( arr.map((n)=>n*n) );//[1, 4, 9,16] 
 console.log( arr.map((n)=>n-1) );//[0, 1, 2, 3]1.2.3.
```

数组的映射，返回一个新数组，其值是通过函数处理过的值

```javascript
let arr = [2,3,5,6]
let arr1 = arr.map(function(item){
   return item +1;
})
console.log(arr1)//[3,4,6,7]  let arr = [2,3,5,6,7,8]

let arr1 = arr.map(function(item){
   return item >5;
})
console.log(arr1)//[false,false,false,true,true,true]1.2.3.4.5.6.7.8.9.10.
```

### 四、 some

some() 方法会依次执行数组的每个元素：

如果有一个元素满足条件，则表达式返回true , 剩余的元素不会再执行检测。 　　
如果没有满足条件的元素，则返回false

```javascript
let arr = [2, 4, 6, 8]; 
let flag = arr.some(function(item) {
    return item > 5 
}); 
console.log(flag); //true1.2.3.4.5.
```

### 五、 every

every（）检测数组中的所有元素是否都满足函数的中的筛选条件
都满足返回true
否则返回false

```javascript
let arr = [2, 4, 6, 8];
let flag = arr.every(function(item) {
    return item > 6 
}); 
console.log(flag); //false ```1.2.3.4.5.
```

### 六、 reduce

从左到右累加数组中的值，最后得到的仍是一个值

```javascript
let arr = [2,3,5,6,7,8,'a'] 
 let arr1 =  arr.reduce(function(val,item,index,origin){
 	//val是累加值，item是当前值，index下标从1开始，arr[0]默认为第一次的累加值，origin是数组本身
	console.log(val,item,index,origin)
	return val+item 
 }) 
 console.log(arr1)// '31a'
```

## 字符串替换所有指定字符

在JavaScript中，有多种实现方法可以替换字符串中的所有指定字符。以下是其中一些常用的方法：

1. 使用String的replace()方法和正则表达式进行替换：

```js
var str = "Hello, world!";
var replacedStr = str.replace(/o/g, "x");
console.log(replacedStr);  
// 输出：Hellx, wxrld!
```

1. 使用split()和join()方法进行替换：

```js
var str = "Hello, world!";
var replacedStr = str.split("o").join("x");
console.log(replacedStr);  
// 输出：Hellx, wxrld!
```

1. 使用正则表达式和replace()方法进行替换：

```js
var str = "Hello, world!";
var replacedStr = str.replace(new RegExp("o", "g"), "x");
console.log(replacedStr);  
// 输出：Hellx, wxrld!
```

1. 使用递归和substring()方法进行替换：

```js
function replaceAll(str, find, replace) {  
    if (str.indexOf(find) === -1) {    
        return str;  
    }  
    return replaceAll(str.replace(find, replace), find, replace);
} 
var str = "Hello, world!";
var replacedStr = replaceAll(str, "o", "x");
console.log(replacedStr);  
// 输出：Hellx, wxrld!
```

这些是几种常见用于替换字符串中所有指定字符的方法，可以根据具体需求选择适合的方法使用。

## 判断对象是否为空

在 JavaScript 中，判断对象是否为空有多种实现方法。以下是几种不同的方法：

方法一：使用 `Object.keys()` 方法判断对象是否有可枚举的属性

```js
function isObjectEmpty(obj) {  
    return Object.keys(obj).length === 0;
}
```

方法二：使用 `for...in` 循环判断对象是否有属性

```js
function isObjectEmpty(obj) {  
    for (let key in obj) {    
        if (obj.hasOwnProperty(key)) {      
            return false;    
        }  
    }  
    return true;
}
```

方法三：使用 `JSON.stringify()` 将对象转换为字符串，然后判断字符串是否为空

```js
function isObjectEmpty(obj) {  
    return JSON.stringify(obj) === '{}';
}
```

## 判断数据类型

### 一、typeof

在JavaScript中，可以使用以下几种方法来判断数据类型：

1. 使用typeof运算符：这是一种快速且简单的方法，可以返回数据的基本类型（number、string、boolean、undefined、object和function）。例如：

```js
typeof 42; 
// "number"typeof "hello"; 
// "string"typeof true; 
// "boolean"typeof {name: "John", age: 30}; 
// "object"typeof function() {}; 
// "function"typeof undefined; 
// "undefined"
```

1. 使用instanceof运算符：这种方法可以判断一个对象是否是指定类型的实例。例如：

```js
var date = new Date();
console.log(date instanceof Date); 
// true var arr = [];
console.log(arr instanceof Array); 
// true var obj = {};
console.log(obj instanceof Object); 
// true function Person() {}
var person = new Person();
console.log(person instanceof Person); 
// true
```

1. 使用Object.prototype.toString.call方法：这种方法返回对象的精确类型，包括内置的类型（如Array、Date等）。例如：

```js
Object.prototype.toString.call(42); 
// "[object Number]"Object.prototype.toString.call("hello"); 
// "[object String]"Object.prototype.toString.call(true); 
// "[object Boolean]"Object.prototype.toString.call({name: "John", age: 30}); 
// "[object Object]"Object.prototype.toString.call(function() {}); 
// "[object Function]"Object.prototype.toString.call(undefined); 
// "[object Undefined]"
```

1. 使用Array.isArray方法：这个方法用于判断一个对象是否是数组类型。例如：

```js
Array.isArray([]); 
// trueArray.isArray([1, 2, 3]); 
// trueArray.isArray({}); 
// falseArray.isArray("hello"); 
// false
```

**总结：**

- `typeof `的返回类型为字符串，值有：number、boolean、string、object、function、undefined、symbol、bigint
- `typeof `一般用来判断基本数据类型，除了判断null会输出"object"，其它都是正确的
- `typeof `判断引用数据类型时，除了判断函数会输出"function",其它都是输出"object"

**注意：这里涉及两个经常考的面试题！**

-  `null` 的数据类型是object （null是一个空的引用对象，是一个占位符）
-  `console.log` 的数据类型是function 
-  对于引用数据类型的判断，使用`typeof`并不准确，所以可以使用`instanceof`来判断引用数据类型

### 二、instanceof 

> instanceof 可以准确的判断引用数据类型，它的原理是检测构造函数的`prototype`属性是否在某个实例对象的原型链上

**语法：**

```js
obj1 instanceof obj2 //obj1 是否是 obj2的实例
```

**示例：**

```js
console.log(9 instanceof Number);                    // false
console.log(true instanceof Boolean);                // false 
console.log('libo' instanceof String);               // false  
console.log([] instanceof Array);                    // true
console.log(function(){} instanceof Function);       // true
console.log({} instanceof Object);                   // true
// 注意以下两组
console.log(typeof null);                            //object
console.log(null instanceof Object);                 //false !!!
console.log(typeof NaN);                             //number
console.log(NaN instanceof Number);                  //false !!!
```

**总结：**

- **`instanceof`** 用来**判断对象**，代码形式为 【obj1 instanceof obj2】（obj2 必须为对象，否则会报错！）
- **`instanceof`** 返回值为**布尔值**

**注意：**

- **`instanceof`**只能用来判断两个对象是否属于实例关系， 而不能判断一个对象实例具体属于哪种类型

### 三、constructor（构造函数）

当一个函数 F被定义时，JS引擎会为F添加 prototype 原型，然后再在 prototype上添加一个 constructor 属性，并让其指向 F 的引用。如下所示：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/849589-20170508125250566-1896556617.png)

当执行 var f = new F() 时，F 被当成了构造函数，f 是F的实例对象，此时 F 原型上的 constructor 传递到了 f 上，因此 f.constructor === F

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/849589-20170508125714941-1649387639.png)

可以看出，F 利用原型对象上的 constructor 引用了自身，当 F 作为构造函数来创建对象时，原型上的 constructor 就被遗传到了新创建的对象上， 从原型链角度讲，构造函数 F 就是新对象的类型。这样做的意义是，让新对象在诞生以后，就具有可追溯的数据类型。

同样，JavaScript 中的内置对象在内部构建时也是这样做的：

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/849589-20170508131800457-2091987664.png)

 🔺**注意：**

- null和undefined是无效的对象，所以他们不会有constructor属性！
- 函数的constructor是不稳定的，主要是因为开发者可以重写prototype，原有的constructor引用会丢失，**constructor会默认为Object**

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/849589-20170508132757347-1999338357.png)

为什么变成了 Object？

因为 prototype 被重新赋值的是一个 { }， { } 是 new Object() 的字面量，因此 new Object() 会将 Object 原型上的 constructor 传递给 { }，也就是 Object 本身。

因此，为了规范开发，在重写对象原型时一般都需要重新给 constructor 赋值，以保证对象实例的类型不被篡改。

### 四、Object.prototype.toString.call()

> toString() 是 Object 的原型方法，调用该方法，默认返回当前对象的 [[Class]] 。这是一个内部属性，其格式为 [object Xxx] ，其中 **Xxx 就是对象的类型**。
>
> 对于 Object 对象，直接调用 toString() 就能返回 [object Object] 。而对于其他对象，则需要通过 call / apply 来调用才能返回正确的类型信息。

```js
Object.prototype.toString.call('') ;              // [object String]
Object.prototype.toString.call(1) ;               // [object Number]
Object.prototype.toString.call(true) ;            // [object Boolean]
Object.prototype.toString.call(Symbol());         // [object Symbol]
Object.prototype.toString.call(undefined) ;       // [object Undefined]
Object.prototype.toString.call(null) ;            // [object Null]
Object.prototype.toString.call(new Function()) ;  // [object Function]
Object.prototype.toString.call(new Date()) ;      // [object Date]
Object.prototype.toString.call([]) ;              // [object Array]
Object.prototype.toString.call(new RegExp()) ;    // [object RegExp]
Object.prototype.toString.call(new Error()) ;     // [object Error]
Object.prototype.toString.call(document) ;        // [object HTMLDocument]
Object.prototype.toString.call(window) ;          // [object global] window 是全局对象 global 的引用
```