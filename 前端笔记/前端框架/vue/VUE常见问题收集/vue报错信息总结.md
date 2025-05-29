报错信息：\[Vue warn\]: The data property"is already declared as a prop. Use prop default value instead
==================================================================================================

![](//upload-images.jianshu.io/upload_images/15777833-589271871f0731cc.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

图片.png

  

报错原因：父组件里定义的属性并且通过props传给了子组件，子组件里不要再定义，否则会报错

报错信息：\[Vue warn\]: Computed property "reversedMessage" was assigned to but it has no setter.
============================================================================================

![](//upload-images.jianshu.io/upload_images/15777833-4d8a59e095322c08.png?imageMogr2/auto-orient/strip|imageView2/2/w/1200/format/webp)

图片.png

  

报错原因：你没有给计算属性设置set函数，却修改了计算属性的值，解决方案就是：给计算属性加上set函数

报错信息怎么看？
========

![](//upload-images.jianshu.io/upload_images/15777833-d218ad4e04c62041.png?imageMogr2/auto-orient/strip|imageView2/2/w/981/format/webp)

图片.png

  

图片.png

命名行里，不同颜色有不同含义，
===============

白色信息表示普通信息

  

图片.png

  

蓝色表示正在编译

图片.png


绿色表示成功

图片.png

  

红色表示报错了

图片.png

报错信息：\[Vue warn\]: Do not use built-in or reserved HTML elements as component id: b
===================================================================================

图片.png

  

报错原因：自定义组件的名称是'b'，而'b'是html提供的标签名，自定义组件的名称是不能跟html提供的标签名一致的

报错信息： <div id="app"> </div> <div class="div2"></div>- Component template should contain exactly one root element. If you are using v-if on multiple elements, use v-else-if to chain them instead.
==================================================================================================================================================================================================

图片.png

  

报错原因：.vue文件里，template下面必须只有1个子元素

  

图片.png

报错信息：Computed property "full\_name" was assigned to but it has no setter.
=========================================================================

图片.png

  

报错原因：修改计算属性的值了，但是计算属性没有setter函数，具体代码如下：

图片.png

报错信息：Module not found: Error: Can't resolve 'Form.vue' in 'C:\\projects\\web0401\\vue\\vue\_demo1\\src\\components'
===================================================================================================================

图片.png

  

报错原因：直接写路径，vue会去node\_modules里找‘Form.vue’，找不到就报错了，注意：在vue里引入组件，跟平时html里引入js的写法略有区别，如果是当前路径，开始路径要加上'./'

报错信息：\[Vue warn\]: Error in v-on handler: "TypeError: "foo" is read-only"
=========================================================================

图片.png

  

报错原因：可能是因为对某个对象使用了Object.freeze，导致里面所有的属性不能被改变

报错信息：\[Vue warn\]: Property or method "show" is not defined on the instance but referenced during render. Make sure that this property is reactive, either in the data option, or for class-based components, by initializing the property. See: [https://vuejs.org/v2/guide/reactivity.html#Declaring-Reactive-Properties](https://links.jianshu.com/go?to=https%3A%2F%2Fvuejs.org%2Fv2%2Fguide%2Freactivity.html%23Declaring-Reactive-Properties).
====================================================================================================================================================================================================================================================================================================================================================================================================================================================

found in  
\---> <Subject> at src/components/Subject.vue

  

图片.png

  

报错原因：你定义了一个变量名字叫'show'，但是在data和methods里都找不到  
class的值是一个固定的字符串、class的值是一个变量和一个字符串拼接而成，这2种情况，都可以在下面的截图里找到写法：

  

# 报错：error Component name "Home" should always be multi-word vue/multi-word-component-names

原因：
这个报错是由于eslint规则检测到组件名称不符合驼峰或多单词命名规则，而vue/multi-word-component-names是用于检测当前的组件名称是否使用驼峰或多单词命名的。

解决办法：
 1、更改组件命名

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/5efe20704c846f0e96efe4404ac476de.png)

 2、配置eslint规则

在vue.config.js 文件，然后将属性lintOnSave 设置为 false

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ba32177fde1321e8cad1645923903a38.png)

2、路径的配置
    vue.config.js 配置了@代表src目录


        let path = require("path");
    	module.exports = {
    		configureWebpack: (config) => {
    	    	config.resolve = { 
    	      		extensions: ['.js', '.json', '.vue'],
    	      		alias: {
    	       	 		'@': path.resolve(__dirname, './src'),
    	      		}
    	    	}
    	  	}
    	}
    	

# 使用yarn安装依赖时报错 error Error: certificate has expired

![img](https://img-blog.csdnimg.cn/direct/f615777492d9454d93c7f1a5ab32b046.png)

报错的原因：HTTPS 证书验证失败

解决方案：

输入：yarn config list 

查看strict-ssl

![img](https://img-blog.csdnimg.cn/direct/9a2ed4e1eba94d8c8782c087b98b23f4.png)

如果是true，输入：yarn config set strict-ssl false

![img](https://img-blog.csdnimg.cn/direct/e40a866a715c402bacc3d97d8ea87594.png)

此时就解决了，重新安装即可。

