虚拟机装完苹果会发现分辨率只有一个，不能全屏，看起来很别扭，这时需要tool来引导下就能全屏了

[](javascript:;)工具/原料
---------------------

*   darwin.iso（引导作用）
    

[](javascript:;)方法/步骤
---------------------

1.  1
    
    下载好darwin.iso。然后编辑虚拟机设置，然后在CD/DVD将iso导入
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/d2001d7de137c976bcfbb07644672b5fd4462b9f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/c8373cbc7dc5cf678a1818f58e96b814f5d0269f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/d4071b96b814f4d013440561cdfe474ec383239f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
2.  2
    
    打开虚拟机，然后你看见右上角有vmware tools，打开安装
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/f591ab03c8d246feee090f30b8bf3bef344f1e9f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/460fdc8333bf3bef98089d0b3f3ea8db564a1a9f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
3.  3
    
    按照提示输入密码，点击确定就好了
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/b57fb6db574afa3220dbe14454b2dc19cf2c149f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/dd58d02c5b1b1ede4e9b6d8a981fceecd2d90f9f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/f385f299594304018cb9d3f1d66b04d14829059f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/4759c1dae43b3b86d66682e4185653bbf920759f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    END
    

[](javascript:;)方法/步骤2
----------------------

1.  1
    
    用命令符解决
    
2.  2
    
    打开实用工具，找到终端，输入sudo -s回车
    
    然后输入密码（密码不可见，直接输入回车就好了）
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/e1390a31dfb6326cb021547c89532f632285609f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/e177fc9147e833e0c935f0b030ea3e863148599f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
3.  3
    
    然后输入vi /library/preferences/systemconfiguration/com.apple.Boot.plist
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/31097f43d7d44831fcac3b14d40f822b75ee519f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
4.  4
    
    然后再<string></string>输入a（可编译）
    
    然后输入<key>Graphics Mode</key>
    
    <string>1366\*768@60</string>（这是分辨率和刷新率）
    
    然后esc（退出编译）
    
    然后按shift +:
    
    重启虚拟机就行了
    
    ![在VMware上装完苹果系统后不能全屏怎么办](https://exp-picture.cdn.bcebos.com/75af02324b18512c8cb91514ad334884cce3499f.jpg?x-bce-process=image%2Fresize%2Cm_lfit%2Cw_500%2Climit_1%2Fformat%2Cf_auto%2Fquality%2Cq_80)
    
    END
    

经验内容仅供参考，如果您需解决具体问题(尤其法律、医学等领域)，建议您详细咨询相关领域专业人士。

_作者声明：_本篇经验系本人依照真实经历原创，未经许可，谢绝转载。

展开阅读全部

本文转自 <https://jingyan.baidu.com/article/a501d80cf43fc2ec630f5ed0.html>，如有侵权，请联系删除。