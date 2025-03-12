# vue 配置env环境变量失效问题

1.注意变量名要以VUE_APP_开头

2.注意.env.development .env.production要放在项目根目录下（我就是不小心放到了SRC下没发现.......）

3.要在package.json中配置service服务

```json
  "scripts": {
    "serve": "vue-cli-service serve --mode development",
    "dev": "vue-cli-service serve --mode development",
    "build": "vue-cli-service build --mode production",
    "lint": "vue-cli-service lint"
  },
```

注意一一对应 serve默认为development开发模式
