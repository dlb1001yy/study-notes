 

最近安装‘Electron’用于学习。  
按照 [官方教程](https://www.electronjs.org/zh/docs/latest/tutorial/quick-start) 一步步来，但是在安装这一步出错了，总是无法下载安装。

```bash
npm install --save-dev electron
```

错误图示：  
![在这里插入图片描述](https://i-blog.csdnimg.cn/direct/3483c3afae0741be9bdb395fdbad9af2.png#pic_center)  
最后一句说出错原因是:  
‘RequestError: unable to verify the first certificate’（RequestError:无法验证第一个证书），找遍了很多方法，网络也切换了，源也改了，都无效。  
到最后找到了这个方法就解决了：

```bash
npm install -g cnpm --registry=https://registry.npmmirror.com
cnpm install –save-dev electron
```

使用[cnpm](https://so.csdn.net/so/search?q=cnpm&spm=1001.2101.3001.7020)，就下载成功了。

本文转自 <https://blog.csdn.net/qq_45400735/article/details/143097542>，如有侵权，请联系删除。