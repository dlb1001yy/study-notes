# javascript replac javascript replaceall报错

**为什么会出现上面的报错情况**
如果你看到了“TypeError: replaceAll is not a function”这个错误，可能是你的浏览器版本或者Node.js版没有支持此方法。

要注意的是：String.prototype.replaceAll() 方法是在ES2021/ES12中被加入的，很有可能的环境不支持。

**怎么解决呢？**
可以使用“String.prototype.replace()”作为“String.prototype.replaceAll()”的替代品，replace() 只需要在替换的正则表达式中设置一个全局（g）就可以了。这种处理方式了replaceAll（）的处理结果相同。下面来看个对比的例子：

```js
const str = 'foo-bar';

// in older browsers
const result1 = str.replace(/foo/g, 'moo');

// ES12+
const result2 = str.replaceAll('foo', 'moo');

// output: 'moo-bar'
console.log(result1);

console.log(result2);
```

# 谷歌浏览器（Google Chrome）报错“检测到网络更改”（ERR_NETWORK_CHANGED(1)

常见问题
ERR_NAME_NOT_RESOLVED：主机名(网址)不存在。

ERR_INTERNET_DISCONNECTED：设备未连接到互联网。

ERR_CONNECTION_TIMED_OUT 或 ERR_TIMED_OUT：该网页连接耗时过长。可能是互联网连接速度太慢，或者网页过于繁忙。

ERR_CONNECTION_RESET：出现某些问题，导致网页连接中断。

ERR_NETWORK_CHANGED：您的设备与互联网的连接已中断，或者在加载网页时连接到了其他网络。

ERR_CONNECTION_REFUSED：该网页不允许 浏览器连接。

ERR_CACHE_MISS：该网页要求您重新提交之前输入的信息。

ERR_EMPTY_RESPONSE：该网站未发送任何数据，可能出了问题。

ERR_SSL_PROTOCOL_ERROR：该网页发送了 浏览器无法解读的数据。

BAD_SSL_CLIENT_AUTH_CERT：由于客户端证书有误，无法登录到网站(例如银行或工作网站)。

### 第一种方法

清除DNS缓存：
对于Windows用户，打开命令提示符（以管理员身份运行），输入 ipconfig /flushdns 来刷新DNS缓存。
对于Mac和Linux用户，可以执行相应的命令来刷新DNS缓存。

关闭代理设置：
如果你正在使用代理服务器，请确保其配置正确且稳定。在Chrome中检查或关闭代理设置：菜单 > 设置 > 高级 > 系统 > 开发者设置 > 打开代理设置。
更新Chrome浏览器：
检查Chrome是否有可用的更新，有时候旧版本的浏览器可能会遇到此类网络问题。
重置网络设置：
在某些情况下，需要重置网络设置以清除潜在的系统级别问题。
禁用扩展程序：
如果有安装网络相关的扩展程序，尝试禁用它们看是否是由于某个扩展导致的问题。
重置Chrome浏览器：
如果所有基本解决方案都无效，可以考虑将Chrome浏览器恢复到默认设置，但这将删除所有的扩展、主题和个人设置。
联系网络服务提供商：
如果以上方法都不能解决问题，可能是ISP或更深层次的网络问题，此时应联系您的网络服务提供商寻求帮助

### 第二种方法

第 1 步：检查互联网连接状况

确保您的设备已连接到数据网络或 Wi-Fi。

第 2 步：清除缓存

浏览器可能存储了阻止浏览器完整加载该网页的信息。

清除缓存和 Cookie，然后尝试重新加载该网页。

第 3 步：关闭其他标签页、扩展程序和应用

您的设备可能内存不足，无法在运行应用、扩展程序和其他程序的同时加载该网站。

要释放内存，请执行以下操作：

· 关闭除显示此错误消息的标签页以外的所有其他标签页。

· 退出正在运行的其他应用或程序，并暂停所有应用或文件下载任务。

· 在计算机上，卸载 浏览器中不必要的扩展程序。了解如何卸载扩展程序。

在出现错误的标签页上，尝试重新加载该网页。

第 4 步：重新启动设备

程序或应用有时会影响网页的正确加载。

1.重新启动计算机或移动设备。

2.尝试重新加载该网页。

第 5 步：更新 浏览器

第 6 步：检查是否存在恶意软件

# post请求报错 net::ERR_CONNECTION_REFUSED AxiosError code: “ERR_NETWORK“

post请求接口报错net::ERR_CONNECTION_REFUSED，AxiosError中 code: "ERR_NETWORK"。百度了有说跨域有说请求格式不对，我的跨域已经在nodejs中设置了cors，还是不知道什么原因

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/721f1f70c68699c8d9691fccccdaf260.png)



查看network发现请求了两次接口，百度说**strict-origin-when-cross-origin**跨域报错，按照说的操作还是不行![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/4cc9677a393406f582a9d29e384dd5a0.png)

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/5425ef992e2a730494896a39916c34b6.png)



 最后看是请求头不一致，API接口的里的Content-Type：application/x-www-form-urlencoded，前端请求头显示Content-Type:application/json

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/1c6a70c90a9d6d4ddec44f97d32b7b08.png)



前端请求代码传参应该用 **URLSearchParams()，就没问题了**

```arcade
insertTodo(kw){
      this.kw = kw
      console.log('10',kw); 
      const url = 'http://......:3000/tips/insert'
      // let reqData = {
      //   tip: kw.trim()
      // }     //这个写法就会报错
      let reqData = new URLSearchParams()
      reqData.append('tip', kw.trim())
      console.log(this.$route);
      axios.post(url,reqData).then((res)=>{
        console.log('插入结果',res);
      }).catch((err)=>{
        console.log(err);
      })
    },
```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/ff170b150b87c2af37cc143139cd698c.png)

​    前端向后端传输数据时，如果是get传输，直接传在url后;如果是post传输，则在请求体body中传输。在body中的数据格式又有两种，一种是 json 数据格式，另一种是 字符串。具体要用哪种格式取决于后端入参的格式
​    如果后端接收ison数据类型，post 的 headers 需要设置{'content-type': 'application/ison' }，传给后端的数据就形如{'name':'edward’,'age':'25'}
如果后端接收的是(表单)字符串类型，post 的 headers 需设置{'content-type': 'application/x-www-form-urlencoded'}，传输给后端的数据就形如'name=edward&age=25'

# Js引入js三种方法

```js
方法1:在引入该js文件的根html文件使用script标签引入

方法2:在js文件中创建dom元素,并放入html文件的head标签中
// 创建一个新的script标签
var script = document.createElement('script');
// 设置script标签的src属性为要引入的JavaScript文件的URL
script.src = 'path/to/your/javascript/file.js';
// 将script标签添加到页面的head部分或者其他合适的位置
document.head.appendChild(script);

方法3:使用jQuery自带的$.getScript方法
// 使用jQuery的getScript方法动态加载外部JavaScript文件
$.getScript('path/to/your/javascript/file.js', function() {
    // 在文件加载完成后执行的回调函数
    console.log('External JavaScript file loaded successfully');
});
```

# html引入jsencrypt

`jsencrypt` 是一个JavaScript库，用于实现公钥加密。要在HTML中引入`jsencrypt`，你可以通过以下几种方式：

1. 使用CDN引入：

<script src="https://cdnjs.cloudflare.com/ajax/libs/jsencrypt/3.0.0-beta.1/jsencrypt.min.js"></script>

1. 本地文件引入：

   将`jsencrypt`库文件下载到本地项目目录，然后通过相对路径或者绝对路径引入。

<script src="path/to/your/jsencrypt.min.js"></script>

引入`jsencrypt`库后，你可以使用它来加密数据。以下是一个简单的例子：

```js

<!DOCTYPE html>
<html>
<head>
    <title>JSEncrypt Example</title>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jsencrypt/3.0.0-beta.1/jsencrypt.min.js"></script>
</head>
<body>
    <script>
        // 假设你有一个公钥
        var publicKey = `-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE8EsqLnRjMm8WBx8Y9X2Bm5DQhWGF
...
-----END PUBLIC KEY-----`;
        
        // 实例化JSEncrypt对象
        var encrypt = new JSEncrypt();
        
        // 设置公钥
        encrypt.setPublicKey(publicKey);
        
        // 被加密的数据
        var data = "Hello, World!";
        
        // 使用公钥加密数据
        var encrypted = encrypt.encrypt(data);
        
        console.log('Encrypted:', encrypted);
    </script>
</body>
</html>
```

在这个例子中，我们首先通过CDN引入了`jsencrypt`库。然后，我们创建了一个公钥，并使用它来加密一个简单的字符串。加密后的数据会输出到控制台。这个例子展示了如何在一个HTML页面中使用`jsencrypt`库进行公钥加密。

# html引入crypto-js

在HTML中引入`crypto-js`库，通常是通过在HTML文件中使用`<script>`标签来完成。你可以从CDN获取预打包的`crypto-js`库，或者下载到本地然后引入。以下是通过CDN引入`crypto-js`的例子：

```js
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CryptoJS Example</title>
    <!-- 引入CryptoJS库 -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/crypto-js/4.0.0/crypto-js.min.js"></script>
</head>
<body>
    <script>
        // 使用CryptoJS进行哈希
        var hash = CryptoJS.SHA256("Message");
        console.log(hash.toString());
    </script>
</body>
</html>
```

在上面的例子中，我们通过`<script>`标签引入了`crypto-js`的minified版本。在`<script>`标签内，你可以直接使用`CryptoJS`对象来访问库提供的各种加密算法。例如，SHA256，AES，MD5等。

如果你希望使用本地版本的`crypto-js`，你需要将本地文件的路径提供给`src`属性，例如：

<script src="path/to/crypto-js/crypto-js.js"></script>

确保替换`path/to/crypto-js/crypto-js.js`为你本地文件的实际路径。
