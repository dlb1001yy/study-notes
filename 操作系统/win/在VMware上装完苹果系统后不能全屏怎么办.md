虚拟机装完苹果会发现分辨率只有一个，不能全屏，看起来很别扭，这时需要tool来引导下就能全屏了

[](javascript:;)工具/原料
---------------------

*   darwin.iso（引导作用）
    

[](javascript:;)方法/步骤
---------------------

1.  1
    
    下载好darwin.iso。然后编辑虚拟机设置，然后在CD/DVD将iso导入
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/67376b394914cbeb.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/f0e4ffdec7bb02f0.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/1a75510f70cfb214.jpg)
    
2.  2
    
    打开虚拟机，然后你看见右上角有vmware tools，打开安装
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/fbcb600982bc0d4c.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/b3c0692d5994b472.jpg)
    
3.  3
    
    按照提示输入密码，点击确定就好了
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/c9e17207537fefad.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/16b884848a9c7573.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/768b55822cf79991.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/4899b24cca1e42d9.jpg)
    
    END
    

[](javascript:;)方法/步骤2
----------------------

1.  1
    
    用命令符解决
    
2.  2
    
    打开实用工具，找到终端，输入sudo -s回车
    
    然后输入密码（密码不可见，直接输入回车就好了）
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/5e9c72b863346b22.jpg)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/3e52f38cfb04b5d9.jpg)
    
3.  3
    
    然后输入vi /library/preferences/systemconfiguration/com.apple.Boot.plist
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/901c92d94ef15995.jpg)
    
4.  4
    
    然后再<string></string>输入a（可编译）
    
    然后输入<key>Graphics Mode</key>
    
    <string>1366\*768@60</string>（这是分辨率和刷新率）
    
    然后esc（退出编译）
    
    然后按shift +:
    
    重启虚拟机就行了
    
    ![在VMware上装完苹果系统后不能全屏怎么办](../../Typora-Images/external/34b84e93aa5cc5a9.jpg)
    
    END
    

经验内容仅供参考，如果您需解决具体问题(尤其法律、医学等领域)，建议您详细咨询相关领域专业人士。

_作者声明：_本篇经验系本人依照真实经历原创，未经许可，谢绝转载。

展开阅读全部

本文转自 <https://jingyan.baidu.com/article/a501d80cf43fc2ec630f5ed0.html>，如有侵权，请联系删除。