 

### 解决electron打包vue-element-admin项目页面无法跳转的问题

> 说明之前通过这个[教程](https://blog.csdn.net/heavenz19/article/details/136743623)已经打包成功，但是发现进行账号密码登录后页面无法跳转的问题。现在已经解决，所以记录一下。

**1、检查路由模式是否为hash模式，如果不是改成hash模式。**

```javascript
new Router({
	mode: 'hash',
})
```

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/c556f99880fa818221d79202d20ccbd1.png)  
**2、因为会使用 js-cookie的cookie，但是electron是不支持的，但是也不会报错，所以在登录成功以后读写cookie等操作会失败。**

_**解决方法：就是不用 js-cookie了，用本地缓存替换。**_

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/db7b9a6e6fd74802710377ec9b8cb7a9.png)

**3、在vue.config.js文件中，把productionSourceMap设置为true。这之后再重新打包放到electron-quick-start文件里就可以跳转了。**

```javascript
productionSourceMap: true, //设置为true，这里必须设置，否则token读不到还是无法跳转的
```

![在这里插入图片描述](https://i-blog.csdnimg.cn/blog_migrate/00ed616d7a8f7e49b57f779b2efd5ce5.png)

本文转自 <https://blog.csdn.net/heavenz19/article/details/136745022>，如有侵权，请联系删除。