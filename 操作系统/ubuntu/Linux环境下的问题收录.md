用 ./ 运行bash脚本文件出现 报错信息 /usr/bin/env: "bash\\r": 没有那个文件或目录

错误原因：这主要是因为bash后面多了\\r这个字符的原因。在linux终端下，输出\\r会什么都不显示，只是把光标移到行首。于是终端虽然输出了/usr/bin/env bash，但是碰到\\r后，光标会被移到行首，接着输出了:No such file or directory把前面的覆盖掉了。于是出现了那个莫名其妙的出错信息了

解决办法：

    用vim打开sh脚本文件， 重新设置文件的格式

    ：set ff 然后回车  再重新设置下文件格式：

    ：set ff=unix 然后保存退出

    ：wq! 回车

本文转自 <https://www.cnblogs.com/keystone/p/10908264.html>，如有侵权，请联系删除。