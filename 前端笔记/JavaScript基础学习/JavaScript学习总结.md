# JavaScript学习总结一

## JavaScript数组相互转化为json字符串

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

## JavaScript数组处理 filter、 find、map、some、every、reduce 之间的区别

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