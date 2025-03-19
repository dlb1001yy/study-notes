# XMLHttpRequest实现下载文件的功能

方式一：

```js
download("http://.....exportData", {name: "小明", age: 18});
 
function download(url, data) {
    var xhr = new XMLHttpRequest(); //ajax的技术核心是XMLHttpRequest对象
    xhr.open("post", url);
    xhr.setRequestHeader("Content-Type","application/json;charset=UTF-8"); //设置请求头
    xhr.responseType = "blob"; //返回类型blob
    xhr.onreadystatechange = function () {
        if (xhr.readyState == 4) {
            if (xhr.status >= 200 && xhr.status < 300) {
                var data = xhr.response;
                var defaultFileName = xhr.getResponseHeader("Content-Disposition").split(";")[1].split("filename=")[1]; //从响应头中获取文件名
                var filename = decodeURI(defaultFileName); //解码
                //判断浏览器类型
                const uA = window.navigator.userAgent;
                const isIE = /msie\s|trident\/|edge\//i.test(uA) && !!(
                            "uniqueID" in document ||
                            "documentMode" in document ||
                            "ActiveXObject" in window ||
                            "MSInputMethodContext" in window
                          );
                 const blob = new Blob([data], {type: data.type});
                 if (isIE) {
                     navigator.msSaveBlob(blob, filename); // 兼容IE
                 } else {
                     const a = document.createElement("a");
                     const url = window.URL.createObjectURL(blob);
                     a.href = url;
                     a.download = filename;
                     a.click();
                     window.URL.revokeObjectURL(url);
                 }
             }
         }
    };
    xhr.onerror = function() {
        alert("下载失败")
    };
    // 发送ajax请求
    xhr.send(JSON.stringify(data)); // 数据格式，看具体接口情况决定
}
```

方式二：

```js
var xhr = new XMLHttpRequest();
xhr.open('get', '请求url');
//设置请求头
xhr.setRequestHeader(window.AUTH_HEADER, window.localStorage.getItem(window.TOKEN_NAME));
//设置响应类型
xhr.responseType = 'blob';
xhr.onload = function (e) {
    if (this.status == 200) {
        var filename = xhr.getResponseHeader("Content-disposition").slice(9);
        var blob = this.response;
        var a = document.createElement('a');
        var url = URL.createObjectURL(blob);
        a.href = url;
        a.download = filename;
        document.body.appendChild(a);
        a.click();
        window.URL.revokeObjectURL(url);
    }
};
xhr.send();
```

# 对比通过fetch API 和 XMLHttpRequest函数进行文件下载

最近项目中涉及到了文件下载，通过发送一个HTTP GET请求来下载一个文件，并使用JavaScript在浏览器中触发该文件的下载，为了方便后续的复习

```js
// 1、如果文件是一个链接
 
const src = "文件url地址"
const fileName = "要保存的文件名字"
let x = new XMLHttpRequest()
x.open('GET', src, true)
x.responseType = 'blob'
x.onload = function () {
     let blobUrl = window.URL.createObjectURL(x.response)
     // 创建<a>标签并设置下载属性
     let link = document.createElement('a')
     link.href = blobUrl
     link.download = fileName // 设置文件名
     // 模拟点击以触发下载
     document.body.appendChild(link)
     link.click()
     // 清理工作
     document.body.removeChild(link)
     window.URL.revokeObjectURL(blobUrl)
}
x.send()
 
或者
 
const src = "文件url地址"
const fileName = "要保存的文件名字"
fetch(src)
    .then(response => response.blob())
    .then(blob => {
        const blobUrl = window.URL.createObjectURL(blob); // 创建blob URL
        const link = document.createElement('a');
        link.href = blobUrl;
        link.download = fileName; // 设置文件名
 
        // 模拟点击以触发下载
        document.body.appendChild(link);
        link.click();
 
        // 清理工作
        document.body.removeChild(link);
        window.URL.revokeObjectURL(blobUrl); // 释放blob URL
    })
    .catch(error => {
        console.error('下载出错:', error);
    });
 
 
// 2、如果文件是接口返回的二进制数据流
// 需要设置请求响应头 responseType 的值为 blob
// 根据需要保存的文件类型，创建带有明确类型的Blob对象
const blob = '请求返回的blob对象'
// fileType 是你希望下载的文件的 MIME 类型。例如：
// 对于 .xlsx 文件：const fileType = 
// "application/vnd.openxmlformatsofficedocument.spreadsheetml.sheet";
// 对于 .zip 文件：const fileType = "application/zip";
const typedBlob = new Blob([blob], { type: fileType });
const blobUrl = window.URL.createObjectURL(typedBlob ); // 创建blob URL
const link = document.createElement('a');
link.href = blobUrl;
link.download = fileName; // 设置文件名
 
// 模拟点击以触发下载
document.body.appendChild(link);
link.click();
 
// 清理工作
document.body.removeChild(link);
window.URL.revokeObjectURL(blobUrl); // 释放blob URL
```

# blob数据怎么转json

在JavaScript中，可以使用JSON.parse()方法将Blob数据转换为JSON。首先，需要将Blob转换为文本格式，然后再进行解析。以下是一个示例代码：

```js
// 假设blobData是你的Blob数据
var blobData = /* 这里是你的Blob数据获取方式 */;

// 将Blob数据读取为文本
blobData.text().then(function(text) {
    // 将文本转换为JSON对象
    var jsonData = JSON.parse(text);
    console.log(jsonData); // 输出转换后的JSON对象
}).catch(function(error) {
    console.error('Error reading Blob as text:', error);
});
```

如果你是在Node.js环境中，可以使用流来读取Blob数据，然后解析为JSON：

```js
var blobStream = require('blob-stream');
var fs = require('fs');

// 假设blobData是你的Blob数据
var blobData = /* 这里是你的Blob数据获取方式 */;

// 创建一个可写流来接收数据
var writeStream = fs.createWriteStream('output.json');

// 读取Blob数据并写入到文件
blobData.stream().pipe(writeStream);

writeStream.on('finish', function() {
    // 读取文件并转换为JSON
    var jsonData = require('fs').readFileSync('output.json', 'utf8');
    jsonData = JSON.parse(jsonData);
    console.log(jsonData); // 输出转换后的JSON对象
});

writeStream.on('error', function(err) {
    console.error('Error writing to file:', err);
});	
```

