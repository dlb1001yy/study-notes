# Python向Excel写入内容的常用方法大全

## 前言

在数据处理和分析中，将Python中的数据写入Excel是一项常见任务。

本文将介绍几种常见的方法，以及如何使用它们向Excel中写入内容。



## 方法一：使用openpyxl库

`openpyxl`是一个功能强大的库，用于读写Excel文件。以下是一个简单的使用示例：

```python
import openpyxl

# 创建一个新的Excel工作簿
workbook = openpyxl.Workbook()

# 获取默认的工作表
sheet = workbook.active

# 写入数据
sheet['A1'] = '姓名'
sheet['B1'] = '年龄'

# 添加一行数据
sheet.append(['Alice', 25])

# 保存工作簿
workbook.save('example.xlsx')

```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20231204150506119.png)



## 方法二：使用pandas库

`pandas`是一个强大的数据处理库，也支持将数据写入Excel文件。以下是一个示例：

```python
import pandas as pd

# 创建一个DataFrame
data = {'姓名': ['Bob', 'Alice'], '年龄': [30, 25]}
df = pd.DataFrame(data)

# 将DataFrame写入Excel文件
df.to_excel('example_pandas.xlsx', index=False)

```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20231204150506120.png)



## 方法三：使用xlwt和xlrd库

`xlwt`和`xlrd`是处理Excel的两个经典库。`xlwt`用于写入Excel，而`xlrd`用于读取Excel。以下是一个简单的使用示例：

```python
import xlwt

# 创建一个工作簿
workbook = xlwt.Workbook()

# 添加一个工作表
sheet = workbook.add_sheet('Sheet1')

# 写入数据
sheet.write(0, 0, '姓名')
sheet.write(0, 1, '年龄')
sheet.write(1, 0, 'Bob')
sheet.write(1, 1, 30)

# 保存工作簿
workbook.save('example_xlwt.xls')

```

![img](https://gitee.com/dlbyy/dlb-file/raw/master/Typora-Images/20231204150507121.png)

以上就是向excel表格中写入内容的几种方法了，大家可以根据自己的习惯选择其一即可。