## 创建镜像和挂载点

1. 确认磁盘有剩余空间是否可用
df -h /
1. 剩余空间可用，根目录地下创建dataDackup
cd /
mkdir dataDackup
1. 创建 20G 固定大小镜像文件
dd if=/dev/zero of=/dataDackup/mysql_ts_operate_log.img bs=1M count=20480 status=progress
1. 进入dataDackup目录中
cd /dataDackup
1. 格式化镜像文件为 XFS
mkfs.xfs /dataDackup/mysql_ts_operate_log.img
1. 创建挂载点并挂载
mkdir -p mysql_ts
修正所有者与权限
chown mysql:mysql /dataDackup/mysql_ts
chmod 755 /dataDackup/mysql_ts        # 保守起见先用 755，确认成功后可改为 750
执行挂载
mount -o loop /dataDackup/mysql_ts_operate_log.img mysql_ts
1. 执行命令查看挂载点详情
df -h /dataDackup/mysql_ts
1. 配置开机自动挂载，编辑 /etc/fstab，追加一行：
打开fstab
vim /etc/fstab
fstab，追加一行
/dataDackup/mysql_ts_operate_log.img  /dataDackup/mysql_ts  xfs  loop,defaults  0 0
验证配置：
mount -a

## 以下为mysql的脚本语句，打开MySQL命令界面执行

1.在 MySQL 中创建表空间（指向新路径）

CREATE TABLESPACE ts_operate_log ADD DATAFILE '/dataDackup/mysql_ts/operate_log.ibd' ENGINE = InnoDB;

2.移动现有表到通用表空间
ALTER TABLE operate_log TABLESPACE = ts_operate_log;

3.查看表空间和日志表是否关联成功
SELECT 
    t.NAME AS table_name,
    ts.NAME AS tablespace_name,
    ts.SPACE_TYPE
FROM 
    INFORMATION_SCHEMA.INNODB_SYS_TABLES t
JOIN 
    INFORMATION_SCHEMA.INNODB_SYS_TABLESPACES ts 
    ON t.SPACE = ts.SPACE
WHERE 
    t.NAME = 'anyikongku/operate_log';

	--table_name 显示为 数据库名/表名
	--tablespace_name 应为 ts_operate_log
	--SPACE_TYPE 应为 General（表示通用表空间）

## 创建的空间满了，进行处理

### 清理表和表空间

1.通过df -h /dataDackup/mysql_ts查看使用率超过 80% 时告警，提前清理历史数据或扩容

2.清理数据
-- 1. 删除业务表operate_log的数据

-- 2. 删除并重建表空间
	DROP TABLESPACE ts_operate_log;
	-- 此时可删除并重新创建 loop 镜像文件（或直接重用）
	CREATE TABLESPACE ts_operate_log ADD DATAFILE '/dataDackup/mysql_ts/operate_log.ibd' ENGINE=InnoDB;
-- 3. 重新建表并导入数据
CREATE TABLE operate_log (...) TABLESPACE = ts_operate_log;

### 扩容从 1G 扩到 2G

1.检查空间

df -h /

2.扩大文件

sudo truncate -s 2G /dataDackup/mysql_ts_operate_log.img

3.找到 loop 设备并刷新

LOOP_DEV=$(losetup -j /dataDackup/mysql_ts_operate_log.img | awk -F: '{print $1}')
sudo losetup -c $LOOP_DEV

4.扩展文件系统

sudo xfs_growfs /dataDackup/mysql_ts

5.确认

df -h /dataDackup/mysql_ts

以ts_operate_log表空间，和业务表operate_log

### 删除表空间、镜像和挂载目录

1.备份与表空间有关表的的数据，并且删除掉表
mysqldump -u root -p --single-transaction anyikongku operate_log > operate_log_backup.sql
DROP TABLE operate_log
2.删除掉表空间
DROP TABLESPACE ts_operate_log;

3.卸载 loop 挂载点

检查挂载状态

mount | grep /dataDackup/mysql_ts

4.如果已挂载，卸载

sudo umount /dataDackup/mysql_ts
5.创建删除业务表
CREATE TABLE `operate_log` (
  `LogID` bigint(50) NOT NULL AUTO_INCREMENT,
  `oper_id` varchar(50) DEFAULT NULL,
  `model_name` varchar(200) DEFAULT NULL,
  `oper_date` datetime NOT NULL,
  `oper_desc` text,
  `oper_Sign` varchar(20) DEFAULT NULL,
  `result` varchar(255) DEFAULT NULL COMMENT '1成功，非1失败',
  `visitip` varchar(50) DEFAULT NULL,
  `logType` int(11) DEFAULT '0' COMMENT '0信息，1警告，2严重',
  PRIMARY KEY (`LogID`) USING BTREE
) ENGINE=InnoDB AUTO_INCREMENT=8905 DEFAULT CHARSET=utf8 ROW_FORMAT=DYNAMIC;