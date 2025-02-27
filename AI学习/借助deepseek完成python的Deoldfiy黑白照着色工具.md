最近deepseek火热，试试看能否协助完成制作一款工具，用于给黑白照片着色。

打开deepseek，注册完后，输入需求，给我推荐了deoldify，制作过程总结为以下几步：

1\. Python环境搭建直接忽略

2.Deoldfiy依赖库下载安装，训练模型models下载（需要梯子）

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206104852367-1328506294.png)

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206104920017-740239142.png)

3\. 运行查看效果

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206104928614-779089980.png)

代码执行会报错，只需要根据报错提示修改即可：

大概意思就是torch.load会有安全问题，需要把默认的权重值改为false

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206104954631-1258153746.png)

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206104958780-389522262.png)

运行效果：

前

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206105014222-1722353024.png)

后

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206105037083-713787768.png)

 4. windows界面代码

使用tkinter，只需要一个滑动条用于调整渲染因子，一个按钮用于获取输入图片的路径，运行后在图片路径生成着色好的图片，界面是这个样子：

![](https://img2024.cnblogs.com/blog/654579/202502/654579-20250206105042442-1221858979.png)

 5. 打包成windows可执行工具

刚开始使用Pyinstller，但是执行后运行出错，不想去检查，直接更换为Nuitka，虽然打包时间耗时，但是最终的exe可以执行，需要注意的是，models文件夹也要一同加入到exe的同一个路径下。

 执行命令：nuitka --standalone --onefile --enable-plugin=tk-inter C:\\Users\\6855ufs\\Desktop\\deepseek\\transfer\_photo. py

6\. 源码展示

[![复制代码](//assets.cnblogs.com/images/copycode.gif)](javascript:void(0); "复制代码")

import os
from deoldify import device
from deoldify.device\_id import DeviceId
# from deoldify.visualize import get\_image\_colorizer
from deoldify.visualize import \*

import tkinter  # 用于绘图
from tkinter.filedialog import askdirectory, askopenfilename  # 获取文件目录，文件夹目录
render\_factor \= 35

def run\_main():
    print("get\_argument")
    input\_file\_path \= askopenfilename()
    print(input\_file\_path)
    output\_file\_path \= input\_file\_path.replace('.jpg', '\-fix.jpg')
    print(output\_file\_path)
    print("songsong ready 1111")

    # 设置设备（GPU 或 CPU）
    device.set(device=DeviceId.CPU)  # 如果有 GPU，使用 GPU0；否则使用 CPU

    # torch.serialization.add\_safe\_globals(\[partial\])
    print("songsong ready 2222")
    # 初始化 DeOldify 模型
    colorizer = get\_image\_colorizer(artistic=True)
    print("songsong ready 3333")
    # 输入和输出路径
    input\_image\_path = input\_file\_path  # 'C:\\\\Users\\\\6855ufs\\\\Desktop\\\\deepseek\\\\1.jpg'  # 替换为你的老照片路径
    output\_image\_path = output\_file\_path  # 'C:\\\\Users\\\\6855ufs\\\\Desktop\\\\deepseek\\\\2.jpg'  # 替换为输出路径

    # 为照片上色
    try:
        # 渲染因子（render\_factor）控制上色的细节程度，值越大细节越多
        # render\_factor = 35  # 可以尝试调整这个值（范围 10-40）

        print("factor is ")
        print(type(render\_factor))
        print(render\_factor)
        result \= colorizer.get\_transformed\_image(
            path\=input\_image\_path,
            render\_factor\=render\_factor,
            watermarked\=False
        )

        # 保存上色后的照片
        result.save(output\_image\_path)
        print(f"上色完成！结果已保存到: {output\_image\_path}")

    except Exception as e:
        print(f"上色失败: {str(e)}")

    l1 \= tkinter.Label(window, text=output\_file\_path + ' is generate')
    l1.pack()

def on\_scale\_change(value):
    print(f"渲染因子：{value}")
    global render\_factor
    render\_factor \= int(value)


window \= tkinter.Tk()
window.title('photo-add-color')
window.geometry('500x360')

scale \= tkinter.Scale(window, from\_=10, to=40, orient=tkinter.HORIZONTAL, label="渲染因子", command=on\_scale\_change)
scale.pack()

b1 \= tkinter.Button(window, text="打开图片并运行", command=run\_main)
b1.pack()

window.mainloop()

[![复制代码](//assets.cnblogs.com/images/copycode.gif)](javascript:void(0); "复制代码")

 exe工具和源码下载链接：

通过网盘分享的文件：deoldify-tool.zip  
链接: https://pan.baidu.com/s/1QLnxS4KRiGNuUw2JEAoKFg?pwd=cjpf 提取码: cjpf

欢迎加v好友（zsy551864489）打赏

本文转自 <https://www.cnblogs.com/songsongman/p/18700696>，如有侵权，请联系删除。