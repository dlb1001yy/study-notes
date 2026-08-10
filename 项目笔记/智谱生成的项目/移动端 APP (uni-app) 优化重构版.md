基于对提供的《Java程序员博客系统完整方案》中“六、移动端APP (uni-app)”部分的分析，现有代码存在以下可优化点及缺失部分：

1.  **代码风格**：原代码使用了 Vue 2 的 Options API（`data`, `methods`），而 Uni-App 在 2026 年已全面支持并推荐 Vue 3 的 Composition API (`<script setup>`)。
2.  **网络层封装**：缺乏请求拦截器，无法自动处理 JWT Token 认证和统一的错误提示。
3.  **Markdown 渲染**：文章详情页直接使用 `rich-text` 渲染 `content` 字符串，无法解析 Markdown 语法（标题、代码块等），需要引入解析库。
4.  **组件化**：首页中的文章列表项逻辑重复，应提取为公共组件。
5.  **缺失页面**：`pages.json` 中配置了 `mine/index.vue`（我的），但原文档未提供代码。

以下是针对该部分的重构、优化及补全内容：

---

### 六、移动端 APP (uni-app) [优化重构版]

#### 6.1 项目结构优化

```
blog-app/
├── common/                # 公共配置与工具
│   ├── config.js         # 基础配置 (API地址等)
│   ├── request.js        # 网络请求封装 (拦截器)
│   └── api.js            # 接口定义
├── components/            # 公共组件
│   ├── ArticleItem.vue   # 文章列表卡片组件
│   └── Loading.vue       # 加载状态组件
├── utils/                 # 工具类
│   └── markdown.js       # Markdown解析工具
├── static/                # 静态资源 (图片、图标)
├── pages/                 # 页面
│   ├── index/            # 首页
│   ├── article/          # 文章详情
│   ├── resume/           # 简历
│   └── mine/             # 我的 (新增)
├── App.vue
├── main.js
├── manifest.json
└── pages.json
```

#### 6.2 核心配置与网络层重构

**1. 基础配置 (`common/config.js`)**
```javascript
export const BASE_URL = 'http://localhost:8080/api' // 生产环境请更换为实际域名
export const TOKEN_KEY = 'uni_app_token'
```

**2. 请求封装 (`common/request.js`)**
*优化点：增加 Token 自动注入、统一错误处理、Loading 状态管理*

```javascript
import { BASE_URL, TOKEN_KEY } from './config.js'

const pendingRequest = new Map()

// 生成请求Key
const generateRequestKey = (config) => {
  const { method, url, params, data } = config
  return [method, url, JSON.stringify(params), JSON.stringify(data)].join('&')
}

const request = (options) => {
  // 防止重复提交
  const requestKey = generateRequestKey(options)
  if (pendingRequest.has(requestKey)) {
    return Promise.reject(new Error('请求重复'))
  }
  pendingRequest.set(requestKey, true)

  // 显示 Loading
  if (options.loading !== false) {
    uni.showLoading({ title: '加载中...', mask: true })
  }

  return new Promise((resolve, reject) => {
    const token = uni.getStorageSync(TOKEN_KEY)
    
    uni.request({
      url: BASE_URL + options.url,
      method: options.method || 'GET',
      data: options.data || options.params,
      header: {
        'Content-Type': 'application/json',
        'Authorization': token ? `Bearer ${token}` : '',
        ...options.header
      },
      success: (res) => {
        if (res.statusCode === 200) {
          if (res.data.code === 200) {
            resolve(res.data)
          } else {
            // 业务错误
            uni.showToast({ title: res.data.message || '请求失败', icon: 'none' })
            reject(res.data)
          }
        } else if (res.statusCode === 401) {
          // Token过期，跳转登录
          uni.removeStorageSync(TOKEN_KEY)
          uni.showToast({ title: '登录已过期', icon: 'none' })
          setTimeout(() => uni.reLaunch({ url: '/pages/mine/login' }), 1500)
          reject(res)
        } else {
          uni.showToast({ title: '网络异常', icon: 'none' })
          reject(res)
        }
      },
      fail: (err) => {
        uni.showToast({ title: '网络连接失败', icon: 'none' })
        reject(err)
      },
      complete: () => {
        uni.hideLoading()
        pendingRequest.delete(requestKey)
      }
    })
  })
}

export default request
```

**3. 接口定义 (`common/api.js`)**
*优化点：结构化定义接口*

```javascript
import request from './request.js'

export default {
  // 文章
  getArticles(params) {
    return request({ url: '/portal/articles/page', method: 'GET', data: params })
  },
  getArticleDetail(id) {
    return request({ url: `/portal/articles/${id}`, method: 'GET' })
  },
  likeArticle(id) {
    return request({ url: `/portal/articles/${id}/like`, method: 'POST' })
  },
  
  // 评论
  getComments(articleId) {
    return request({ url: `/portal/comments/${articleId}`, method: 'GET' })
  },
  addComment(data) {
    return request({ url: '/portal/comments', method: 'POST', data })
  },

  // 简历
  getResume() {
    return request({ url: '/portal/resume', method: 'GET' })
  },
  
  // 用户 (新增)
  login(data) {
    return request({ url: '/auth/login', method: 'POST', data })
  },
  getUserInfo() {
    return request({ url: '/user/info', method: 'GET' }) // 假设后端有此接口
  }
}
```

**4. Markdown 解析工具 (`utils/markdown.js`)**
*优化点：解决原代码 `rich-text` 无法渲染 Markdown 的问题*
*注：需先 npm install marked 或使用 uni-app 插件市场的 markdown 渲染组件，此处以 marked 为例*

```javascript
// 假设项目中已引入 marked 库 (npm install marked)
import marked from 'marked'

// 配置 marked 选项
marked.setOptions({
  breaks: true, // 支持 Github 换行
  gfm: true     // 支持 Github 风格 Markdown
})

export const parseMarkdown = (markdownText) => {
  if (!markdownText) return ''
  try {
    return marked.parse(markdownText)
  } catch (e) {
    console.error('Markdown解析失败', e)
    return markdownText
  }
}
```

#### 6.3 公共组件提取 (新增)

**文章卡片组件 (`components/ArticleItem.vue`)**

```vue
<template>
  <view class="article-item" @click="goDetail">
    <image v-if="article.coverImage" :src="article.coverImage" class="cover" mode="aspectFill" />
    <view class="content">
      <view class="meta">
        <text :class="['badge', `type-${article.type}`]">{{ typeMap[article.type] }}</text>
        <text class="date">{{ article.createTime.slice(0, 10) }}</text>
      </view>
      <text class="title">{{ article.title }}</text>
      <text class="summary">{{ article.summary }}</text>
      <view class="footer">
        <text class="stat">👁 {{ article.viewCount }}</text>
        <text class="stat" v-if="article.categoryName">📁 {{ article.categoryName }}</text>
      </view>
    </view>
  </view>
</template>

<script setup>
import { computed } from 'vue'
const props = defineProps({ article: Object })
const emit = defineEmits(['click'])

const typeMap = { 0: '原创', 1: '转载', 2: '翻译' }

const goDetail = () => {
  emit('click', props.article.id)
}
</script>

<style lang="scss" scoped>
.article-item { display: flex; gap: 12px; padding: 12px; background: #fff; border-radius: 8px; margin-bottom: 10px; }
.cover { width: 100px; height: 80px; border-radius: 4px; flex-shrink: 0; background: #f5f5f5; }
.content { flex: 1; display: flex; flex-direction: column; justify-content: space-between; }
.meta { display: flex; justify-content: space-between; font-size: 12px; color: #999; margin-bottom: 4px; }
.badge { padding: 2px 6px; border-radius: 2px; color: #fff; font-size: 10px; }
.type-0 { background: #409eff; } .type-1 { background: #e6a23c; } .type-2 { background: #67c23a; }
.title { font-size: 15px; font-weight: bold; color: #333; margin-bottom: 4px; overflow: hidden; text-overflow: ellipsis; display: -webkit-box; -webkit-line-clamp: 1; -webkit-box-orient: vertical; }
.summary { font-size: 12px; color: #666; overflow: hidden; text-overflow: ellipsis; display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; }
.footer { display: flex; gap: 12px; font-size: 11px; color: #999; }
</style>
```

#### 6.4 页面代码重构

**1. 首页 (`pages/index/index.vue`)**
*优化点：使用 Vue 3 Script Setup，引入公共组件，优化分页逻辑*

```vue
<template>
  <view class="container">
    <view class="banner">
      <text class="title">Java码农笔记</text>
    </view>
    
    <view class="tabs">
      <text v-for="tab in tabs" :key="tab.value" 
            :class="['tab', activeTab === tab.value ? 'active' : '']"
            @click="switchTab(tab.value)">
        {{ tab.label }}
      </text>
    </view>
    
    <view class="list">
      <ArticleItem v-for="item in list" :key="item.id" :article="item" @click="goDetail" />
    </view>
    
    <view class="status" v-if="loading">加载中...</view>
    <view class="status" v-else-if="!hasMore">没有更多了</view>
  </view>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import api from '@/common/api.js'
import ArticleItem from '@/components/ArticleItem.vue'

const tabs = [
  { label: '全部', value: 'all' },
  { label: '原创', value: 'original' },
  { label: '转载', value: 'reproduced' },
  { label: '翻译', value: 'translated' }
]
const typeMap = { all: null, original: 0, reproduced: 1, translated: 2 }

const activeTab = ref('all')
const list = ref([])
const page = ref(1)
const loading = ref(false)
const hasMore = ref(true)

const fetchData = async () => {
  if (loading.value || !hasMore.value) return
  loading.value = true
  
  try {
    const res = await api.getArticles({
      current: page.value,
      size: 10,
      type: typeMap[activeTab.value]
    })
    
    if (page.value === 1) list.value = []
    list.value = [...list.value, ...res.data.records]
    hasMore.value = res.data.records.length === 10
  } finally {
    loading.value = false
  }
}

const switchTab = (val) => {
  if (activeTab.value === val) return
  activeTab.value = val
  page.value = 1
  hasMore.value = true
  list.value = []
  fetchData()
}

const goDetail = (id) => {
  uni.navigateTo({ url: `/pages/article/detail?id=${id}` })
}

// 触底加载
onReachBottom = () => {
  if (!loading.value && hasMore.value) {
    page.value++
    fetchData()
  }
}

// 下拉刷新
onPullDownRefresh = async () => {
  page.value = 1
  hasMore.value = true
  await fetchData()
  uni.stopPullDownRefresh()
}

onMounted(() => fetchData())
</script>

<style lang="scss" scoped>
.banner { padding: 30px; background: linear-gradient(135deg, #667eea, #764ba2); color: #fff; text-align: center; }
.tabs { display: flex; background: #fff; padding: 10px; border-bottom: 1px solid #eee; }
.tab { flex: 1; text-align: center; font-size: 14px; color: #666; position: relative; }
.tab.active { color: #409eff; font-weight: bold; }
.tab.active::after { content: ''; position: absolute; bottom: -8px; left: 50%; transform: translateX(-50%); width: 20px; height: 3px; background: #409eff; border-radius: 2px; }
.list { padding: 10px; }
.status { text-align: center; padding: 15px; color: #999; font-size: 12px; }
</style>
```

**2. 文章详情 (`pages/article/detail.vue`)**
*优化点：集成 Markdown 渲染，修复原代码中 `rich-text` 的显示问题，优化评论区*

```vue
<template>
  <view class="detail" v-if="article">
    <view class="header">
      <text class="title">{{ article.title }}</text>
      <view class="meta">
        <text>{{ article.createTime }}</text>
        <text>👁 {{ article.viewCount }}</text>
      </view>
    </view>
    
    <!-- Markdown 渲染内容 -->
    <view class="content markdown-body">
      <rich-text :nodes="htmlContent"></rich-text>
    </view>
    
    <view class="actions">
      <button class="btn" @click="handleLike">❤ 点赞 ({{ article.likeCount }})</button>
    </view>
    
    <!-- 评论区 -->
    <view class="comments">
      <view class="comment-form">
        <input v-model="form.nickname" placeholder="昵称" class="input" />
        <textarea v-model="form.content" placeholder="说点什么..." class="textarea" />
        <button class="submit-btn" @click="submitComment">发表</button>
      </view>
      <view class="comment-list">
        <view class="comment-item" v-for="c in comments" :key="c.id">
          <text class="name">{{ c.nickname }}</text>
          <text class="text">{{ c.content }}</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref, computed, onLoad } from 'vue'
import api from '@/common/api.js'
import { parseMarkdown } from '@/utils/markdown.js'

const article = ref(null)
const comments = ref([])
const form = ref({ nickname: '', content: '' })

// 将 Markdown 转为 HTML
const htmlContent = computed(() => {
  return parseMarkdown(article.value?.content || '')
})

onLoad(async (options) => {
  const res = await api.getArticleDetail(options.id)
  article.value = res.data
  const cRes = await api.getComments(options.id)
  comments.value = cRes.data || []
})

const handleLike = async () => {
  await api.likeArticle(article.value.id)
  article.value.likeCount++
  uni.showToast({ title: '点赞成功' })
}

const submitComment = async () => {
  if (!form.value.nickname || !form.value.content) return uni.showToast({ title: '请填写完整', icon: 'none' })
  await api.addComment({ ...form.value, articleId: article.value.id })
  uni.showToast({ title: '评论成功' })
  form.value.content = ''
  // 刷新评论...
}
</script>

<style lang="scss" scoped>
.header { padding: 15px; background: #fff; margin-bottom: 10px; }
.title { font-size: 18px; font-weight: bold; display: block; margin-bottom: 8px; }
.meta { display: flex; gap: 15px; font-size: 12px; color: #999; }
.content { padding: 15px; background: #fff; min-height: 300px; }
.actions { padding: 10px; background: #fff; margin-top: 10px; }
.btn { width: 100%; background: #f56c6c; color: #fff; font-size: 14px; }
.comments { padding: 15px; margin-top: 10px; background: #fff; }
.input, .textarea { width: 100%; border: 1px solid #eee; padding: 8px; margin-bottom: 8px; border-radius: 4px; font-size: 13px; }
.textarea { height: 80px; }
.submit-btn { background: #409eff; color: #fff; width: 100%; font-size: 14px; }
.comment-item { border-bottom: 1px solid #eee; padding: 10px 0; }
.name { color: #409eff; font-size: 12px; font-weight: bold; }
.text { display: block; margin-top: 4px; font-size: 13px; color: #333; }

/* 简单的 Markdown 样式模拟，实际项目中建议引入 github-markdown-css */
.markdown-body { font-size: 14px; line-height: 1.6; }
</style>
```

#### 6.5 缺失页面生成：我的 (`pages/mine/index.vue`)

```vue
<template>
  <view class="mine-page">
    <!-- 头部信息 -->
    <view class="header">
      <image :src="userInfo.avatar || '/static/default-avatar.png'" class="avatar" mode="aspectFill" />
      <view class="info" v-if="isLogin">
        <text class="name">{{ userInfo.nickname || '管理员' }}</text>
        <text class="email">{{ userInfo.email || 'admin@javalog.com' }}</text>
      </view>
      <view class="info" v-else>
        <text class="name" @click="goLogin">点击登录</text>
      </view>
    </view>
    
    <!-- 菜单列表 -->
    <view class="menu-list">
      <view class="menu-item" @click="goPage('/pages/resume/index')">
        <text>📄 我的简历</text>
        <text class="arrow">></text>
      </view>
      <view class="menu-item" @click="goPage('/pages/about/index')">
        <text>ℹ️ 关于我们</text>
        <text class="arrow">></text>
      </view>
    </view>
    
    <!-- 登录后显示退出按钮 -->
    <view class="logout-wrapper" v-if="isLogin">
      <button class="logout-btn" @click="handleLogout">退出登录</button>
    </view>
  </view>
</template>

<script setup>
import { ref, computed } from 'vue'
import { TOKEN_KEY } from '@/common/config.js'

const userInfo = ref({})
const isLogin = computed(() => !!uni.getStorageSync(TOKEN_KEY))

const goLogin = () => {
  uni.navigateTo({ url: '/pages/mine/login' }) // 需自行实现登录页
}

const goPage = (url) => {
  uni.navigateTo({ url })
}

const handleLogout = () => {
  uni.showModal({
    title: '提示',
    content: '确定退出登录吗？',
    success: (res) => {
      if (res.confirm) {
        uni.removeStorageSync(TOKEN_KEY)
        userInfo.value = {}
        uni.showToast({ title: '已退出' })
      }
    }
  })
}
</script>

<style lang="scss" scoped>
.mine-page { min-height: 100vh; background: #f5f7fa; }
.header { display: flex; align-items: center; padding: 40px 20px; background: linear-gradient(135deg, #667eea, #764ba2); color: #fff; }
.avatar { width: 60px; height: 60px; border-radius: 50%; border: 2px solid rgba(255,255,255,0.5); }
.info { margin-left: 15px; }
.name { font-size: 18px; font-weight: bold; display: block; margin-bottom: 5px; }
.email { font-size: 12px; opacity: 0.8; }
.menu-list { margin-top: 20px; background: #fff; }
.menu-item { display: flex; justify-content: space-between; align-items: center; padding: 15px 20px; border-bottom: 1px solid #eee; font-size: 14px; }
.arrow { color: #ccc; }
.logout-wrapper { margin-top: 40px; padding: 0 20px; }
.logout-btn { width: 100%; background: #fff; color: #f56c6c; border: 1px solid #eee; }
</style>
```

基于《六、移动端 APP (uni-app) [优化重构版]》的目录结构，以下是缺失的核心配置文件、公共组件及重构后的简历页面代码。

### 1. 公共组件

#### `components/Loading.vue` (通用加载组件)
这是一个简单的加载遮罩组件，用于在数据加载时展示。

```vue
<template>
  <view v-if="show" class="loading-container">
    <view class="loading-box">
      <view class="spinner"></view>
      <text class="loading-text">{{ text }}</text>
    </view>
  </view>
</template>

<script setup>
defineProps({
  show: {
    type: Boolean,
    default: false
  },
  text: {
    type: String,
    default: '加载中...'
  }
})
</script>

<style lang="scss" scoped>
.loading-container {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background-color: rgba(255, 255, 255, 0.8);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 9999;
}

.loading-box {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 20px;
  background: rgba(0, 0, 0, 0.7);
  border-radius: 8px;
}

.spinner {
  width: 30px;
  height: 30px;
  border: 3px solid #f3f3f3;
  border-top: 3px solid #409eff;
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin-bottom: 10px;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

.loading-text {
  color: #fff;
  font-size: 14px;
}
</style>
```

---

### 2. 核心配置文件

#### `App.vue` (应用生命周期与全局样式)
```vue
<script>
export default {
  onLaunch: function() {
    console.log('App Launch')
    // 检查更新逻辑可在此处添加
  },
  onShow: function() {
    console.log('App Show')
  },
  onHide: function() {
    console.log('App Hide')
  }
}
</script>

<style lang="scss">
/* 全局变量 */
@import '@/uni.scss';

page {
  background-color: #f5f7fa;
  font-size: 14px;
  color: #303133;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
}

/* 全局样式重置 */
view, text, image, button, input, textarea {
  box-sizing: border-box;
}

button {
  padding: 0;
  margin: 0;
  background: none;
  border: none;
  &::after {
    border: none;
  }
}
</style>
```

#### `main.js` (入口文件)
```javascript
import { createSSRApp } from 'vue'
import App from './App.vue'

export function createApp() {
  const app = createSSRApp(App)
  return {
    app
  }
}
```

#### `manifest.json` (应用配置清单)
```json
{
  "name": "Java码农笔记",
  "appid": "__UNI__JAVA_BLOG",
  "description": "Java程序员个人博客移动端",
  "versionName": "1.0.0",
  "versionCode": "100",
  "transformPx": false,
  "app-plus": {
    "usingComponents": true,
    "nvueStyleCompiler": "uni-app",
    "compilerVersion": 3,
    "splashscreen": {
      "alwaysShowBeforeRender": true,
      "waiting": true,
      "autoclose": true,
      "delay": 0
    },
    "modules": {},
    "distribute": {
      "android": {
        "permissions": [
          "<uses-permission android:name=\"android.permission.CHANGE_NETWORK_STATE\"/>",
          "<uses-permission android:name=\"android.permission.MOUNT_UNMOUNT_FILESYSTEMS\"/>",
          "<uses-permission android:name=\"android.permission.VIBRATE\"/>",
          "<uses-permission android:name=\"android.permission.READ_LOGS\"/>",
          "<uses-permission android:name=\"android.permission.ACCESS_WIFI_STATE\"/>",
          "<uses-feature android:name=\"android.hardware.camera.autofocus\"/>",
          "<uses-permission android:name=\"android.permission.ACCESS_NETWORK_STATE\"/>",
          "<uses-permission android:name=\"android.permission.CAMERA\"/>",
          "<uses-permission android:name=\"android.permission.GET_ACCOUNTS\"/>",
          "<uses-permission android:name=\"android.permission.READ_PHONE_STATE\"/>",
          "<uses-permission android:name=\"android.permission.CHANGE_WIFI_STATE\"/>",
          "<uses-permission android:name=\"android.permission.WAKE_LOCK\"/>",
          "<uses-permission android:name=\"android.permission.FLASHLIGHT\"/>",
          "<uses-permission android:name=\"android.permission.WRITE_SETTINGS\"/>"
        ]
      },
      "ios": {},
      "sdkConfigs": {}
    }
  },
  "quickapp": {},
  "mp-weixin": {
    "appid": "",
    "setting": {
      "urlCheck": false
    },
    "usingComponents": true
  },
  "mp-alipay": {
    "usingComponents": true
  },
  "mp-baidu": {
    "usingComponents": true
  },
  "mp-toutiao": {
    "usingComponents": true
  },
  "uniStatistics": {
    "enable": false
  },
  "vueVersion": "3"
}
```

#### `pages.json` (页面路由配置)
```json
{
  "pages": [
    {
      "path": "pages/index/index",
      "style": {
        "navigationBarTitleText": "首页",
        "enablePullDownRefresh": true,
        "backgroundColor": "#f5f7fa"
      }
    },
    {
      "path": "pages/article/detail",
      "style": {
        "navigationBarTitleText": "文章详情",
        "backgroundColor": "#ffffff"
      }
    },
    {
      "path": "pages/resume/index",
      "style": {
        "navigationBarTitleText": "个人简历",
        "backgroundColor": "#f5f7fa"
      }
    },
    {
      "path": "pages/mine/index",
      "style": {
        "navigationBarTitleText": "我的",
        "backgroundColor": "#f5f7fa"
      }
    },
    {
      "path": "pages/mine/login",
      "style": {
        "navigationBarTitleText": "登录",
        "navigationStyle": "custom"
      }
    }
  ],
  "globalStyle": {
    "navigationBarTextStyle": "white",
    "navigationBarTitleText": "Java码农笔记",
    "navigationBarBackgroundColor": "#409eff",
    "backgroundColor": "#f5f7fa"
  },
  "tabBar": {
    "color": "#909399",
    "selectedColor": "#409eff",
    "borderStyle": "black",
    "backgroundColor": "#ffffff",
    "list": [
      {
        "pagePath": "pages/index/index",
        "iconPath": "static/tab/home.png",
        "selectedIconPath": "static/tab/home-active.png",
        "text": "首页"
      },
      {
        "pagePath": "pages/resume/index",
        "iconPath": "static/tab/resume.png",
        "selectedIconPath": "static/tab/resume-active.png",
        "text": "简历"
      },
      {
        "pagePath": "pages/mine/index",
        "iconPath": "static/tab/mine.png",
        "selectedIconPath": "static/tab/mine-active.png",
        "text": "我的"
      }
    ]
  },
  "easycom": {
    "autoscan": true,
    "custom": {
      "^ArticleItem": "@/components/ArticleItem.vue"
    }
  }
}
```

---

### 3. 页面文件补全

#### `pages/resume/index.vue` (重构版)
*将原来的 Options API 重构为 Vue 3 Composition API (`<script setup>`)*

```vue
<template>
  <view class="resume-page" v-if="resume">
    <!-- 头部信息 -->
    <view class="resume-header">
      <view class="avatar">
        <text>{{ resume.name?.charAt(0) }}</text>
      </view>
      <view class="info">
        <text class="name">{{ resume.name }}</text>
        <text class="job-title">{{ resume.jobTitle }}</text>
        <view class="contact">
          <text v-if="resume.phone">📱 {{ resume.phone }}</text>
          <text v-if="resume.email">📧 {{ resume.email }}</text>
          <text v-if="resume.address">📍 {{ resume.address }}</text>
        </view>
      </view>
    </view>

    <!-- 个人简介 -->
    <view class="section" v-if="resume.summary">
      <view class="section-title">
        <text class="title-icon">👤</text>
        <text>个人简介</text>
      </view>
      <text class="section-content">{{ resume.summary }}</text>
    </view>

    <!-- 技能特长 -->
    <view class="section" v-if="skills.length">
      <view class="section-title">
        <text class="title-icon">💻</text>
        <text>技能特长</text>
      </view>
      <view class="skills-list">
        <view class="skill-item" v-for="skill in skills" :key="skill.name">
          <view class="skill-header">
            <text class="skill-name">{{ skill.name }}</text>
            <text class="skill-level">{{ skill.level }}</text>
          </view>
          <view class="skill-bar">
            <view class="skill-progress" :style="{ width: skill.percent + '%' }"></view>
          </view>
        </view>
      </view>
    </view>

    <!-- 工作经历 -->
    <view class="section" v-if="workExperience.length">
      <view class="section-title">
        <text class="title-icon">💼</text>
        <text>工作经历</text>
      </view>
      <view class="timeline">
        <view class="timeline-item" v-for="(work, index) in workExperience" :key="index">
          <view class="timeline-dot"></view>
          <view class="timeline-content">
            <text class="timeline-company">{{ work.company }}</text>
            <text class="timeline-date">{{ work.startDate }} - {{ work.endDate }}</text>
            <text class="timeline-position">{{ work.position }}</text>
            <text class="timeline-desc">{{ work.description }}</text>
          </view>
        </view>
      </view>
    </view>

    <!-- 项目经验 -->
    <view class="section" v-if="projects.length">
      <view class="section-title">
        <text class="title-icon">📁</text>
        <text>项目经验</text>
      </view>
      <view class="projects-list">
        <view class="project-item" v-for="(project, index) in projects" :key="index">
          <view class="project-header">
            <text class="project-name">{{ project.name }}</text>
            <text class="project-date">{{ project.date }}</text>
          </view>
          <text class="project-role">{{ project.role }}</text>
          <text class="project-desc">{{ project.description }}</text>
          <view class="project-tags" v-if="project.technologies">
            <text class="tag" v-for="tech in project.technologies" :key="tech">{{ tech }}</text>
          </view>
        </view>
      </view>
    </view>

    <!-- 教育背景 -->
    <view class="section" v-if="education.length">
      <view class="section-title">
        <text class="title-icon">🎓</text>
        <text>教育背景</text>
      </view>
      <view class="timeline">
        <view class="timeline-item" v-for="(edu, index) in education" :key="index">
          <view class="timeline-dot"></view>
          <view class="timeline-content">
            <text class="timeline-company">{{ edu.school }}</text>
            <text class="timeline-date">{{ edu.startDate }} - {{ edu.endDate }}</text>
            <text class="timeline-position">{{ edu.major }} ({{ edu.degree }})</text>
            <text class="timeline-desc" v-if="edu.description">{{ edu.description }}</text>
          </view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref, computed, onLoad } from 'vue'
import api from '@/common/api.js'

const resume = ref(null)

// 使用 computed 进行数据解析
const skills = computed(() => {
  if (!resume.value?.skills) return []
  try { return JSON.parse(resume.value.skills) } catch { return [] }
})

const workExperience = computed(() => {
  if (!resume.value?.workExperience) return []
  try { return JSON.parse(resume.value.workExperience) } catch { return [] }
})

const projects = computed(() => {
  if (!resume.value?.projects) return []
  try { return JSON.parse(resume.value.projects) } catch { return [] }
})

const education = computed(() => {
  if (!resume.value?.education) return []
  try { return JSON.parse(resume.value.education) } catch { return [] }
})

onLoad(async () => {
  try {
    const res = await api.getResume()
    resume.value = res.data
  } catch (e) {
    uni.showToast({ title: '简历加载失败', icon: 'none' })
  }
})
</script>

<style lang="scss" scoped>
.resume-page {
  background: #f5f7fa;
  min-height: 100vh;
  padding-bottom: 20px;
}

.resume-header {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 24px 16px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;

  .avatar {
    width: 70px;
    height: 70px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.2);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 28px;
    font-weight: 700;
    flex-shrink: 0;
  }

  .info {
    flex: 1;

    .name {
      font-size: 22px;
      font-weight: 700;
      display: block;
      margin-bottom: 4px;
    }

    .job-title {
      font-size: 14px;
      opacity: 0.9;
      display: block;
      margin-bottom: 8px;
    }

    .contact {
      display: flex;
      flex-direction: column;
      gap: 4px;
      font-size: 12px;
      opacity: 0.85;
    }
  }
}

.section {
  background: #fff;
  margin: 12px;
  border-radius: 8px;
  padding: 16px;

  .section-title {
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 16px;
    font-weight: 600;
    color: #303133;
    margin-bottom: 16px;
    padding-bottom: 8px;
    border-bottom: 2px solid #409eff;

    .title-icon {
      font-size: 18px;
    }
  }

  .section-content {
    font-size: 14px;
    color: #606266;
    line-height: 1.8;
  }
}

.skills-list {
  .skill-item {
    margin-bottom: 16px;

    .skill-header {
      display: flex;
      justify-content: space-between;
      margin-bottom: 6px;

      .skill-name {
        font-size: 14px;
        font-weight: 500;
        color: #303133;
      }

      .skill-level {
        font-size: 12px;
        color: #909399;
      }
    }

    .skill-bar {
      height: 6px;
      background: #ebeef5;
      border-radius: 3px;
      overflow: hidden;

      .skill-progress {
        height: 100%;
        background: linear-gradient(90deg, #409eff, #79bbff);
        border-radius: 3px;
        transition: width 0.5s;
      }
    }
  }
}

.timeline {
  padding-left: 20px;
  position: relative;

  &::before {
    content: '';
    position: absolute;
    left: 5px;
    top: 8px;
    bottom: 8px;
    width: 2px;
    background: #dcdfe6;
  }

  .timeline-item {
    position: relative;
    margin-bottom: 20px;

    .timeline-dot {
      position: absolute;
      left: -20px;
      top: 4px;
      width: 12px;
      height: 12px;
      border-radius: 50%;
      background: #409eff;
      border: 2px solid #fff;
      box-shadow: 0 0 0 2px #409eff;
    }

    .timeline-content {
      .timeline-company {
        font-size: 15px;
        font-weight: 600;
        color: #303133;
        display: block;
      }

      .timeline-date {
        font-size: 12px;
        color: #909399;
        display: block;
        margin: 2px 0;
      }

      .timeline-position {
        font-size: 13px;
        color: #409eff;
        font-weight: 500;
        display: block;
        margin-bottom: 4px;
      }

      .timeline-desc {
        font-size: 13px;
        color: #606266;
        line-height: 1.6;
      }
    }
  }
}

.projects-list {
  .project-item {
    background: #f9fafb;
    border-radius: 6px;
    padding: 12px;
    margin-bottom: 12px;
    border-left: 3px solid #409eff;

    .project-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 4px;

      .project-name {
        font-size: 15px;
        font-weight: 600;
        color: #303133;
      }

      .project-date {
        font-size: 12px;
        color: #909399;
      }
    }

    .project-role {
      font-size: 13px;
      color: #409eff;
      font-weight: 500;
      display: block;
      margin-bottom: 6px;
    }

    .project-desc {
      font-size: 13px;
      color: #606266;
      line-height: 1.6;
      display: block;
      margin-bottom: 8px;
    }

    .project-tags {
      display: flex;
      gap: 4px;
      flex-wrap: wrap;

      .tag {
        font-size: 11px;
        padding: 2px 6px;
        background: #ecf5ff;
        color: #409eff;
        border-radius: 2px;
      }
    }
  }
}
</style>
```

这是因为我们在 `pages.json` 中配置了 `pages/mine/login` 路径，但实际并没有创建该文件。

请创建文件 `pages/mine/login.vue` 并填入以下代码即可解决报错：

#### `pages/mine/login.vue`

```vue
<template>
  <view class="login-container">
    <view class="login-box">
      <view class="header">
        <text class="title">欢迎回来</text>
        <text class="subtitle">Java码农笔记</text>
      </view>
      
      <view class="form">
        <view class="input-item">
          <text class="icon">👤</text>
          <input 
            v-model="form.username" 
            placeholder="请输入用户名" 
            class="input" 
            placeholder-class="placeholder"
          />
        </view>
        
        <view class="input-item">
          <text class="icon">🔒</text>
          <input 
            v-model="form.password" 
            type="password" 
            placeholder="请输入密码" 
            class="input" 
            placeholder-class="placeholder"
          />
        </view>
        
        <button class="login-btn" @click="handleLogin" :loading="loading" :disabled="loading">
          {{ loading ? '登录中...' : '登 录' }}
        </button>
        
        <view class="tips">
          <text class="tip-text">默认账号: admin / admin123</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { TOKEN_KEY } from '@/common/config.js'
import api from '@/common/api.js'

const form = ref({
  username: 'admin',
  password: 'admin123'
})
const loading = ref(false)

const handleLogin = async () => {
  if (!form.value.username || !form.value.password) {
    return uni.showToast({ title: '请输入账号和密码', icon: 'none' })
  }

  loading.value = true
  try {
    const res = await api.login(form.value)
    
    // 保存 Token
    uni.setStorageSync(TOKEN_KEY, res.data.token)
    
    uni.showToast({ title: '登录成功', icon: 'success' })
    
    // 登录成功后的跳转逻辑
    setTimeout(() => {
      const pages = getCurrentPages()
      // 如果有上一页，返回上一页；否则跳转到首页
      if (pages.length > 1) {
        uni.navigateBack()
      } else {
        uni.switchTab({ url: '/pages/index/index' })
      }
    }, 1000)
    
  } catch (error) {
    // 网络请求错误已在 request.js 中统一处理，此处可留空
    console.error('Login failed', error)
  } finally {
    loading.value = false
  }
}
</script>

<style lang="scss" scoped>
.login-container {
  min-height: 100vh;
  display: flex;
  justify-content: center;
  align-items: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 40px 20px;
}

.login-box {
  width: 100%;
  max-width: 400px;
  background: #fff;
  border-radius: 16px;
  padding: 40px 30px;
  box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
}

.header {
  text-align: center;
  margin-bottom: 40px;
}

.title {
  display: block;
  font-size: 24px;
  font-weight: bold;
  color: #303133;
  margin-bottom: 8px;
}

.subtitle {
  font-size: 14px;
  color: #909399;
}

.form {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.input-item {
  display: flex;
  align-items: center;
  background: #f5f7fa;
  border-radius: 8px;
  padding: 0 15px;
  height: 48px;
}

.icon {
  font-size: 18px;
  margin-right: 10px;
}

.input {
  flex: 1;
  font-size: 15px;
  color: #303133;
  height: 100%;
}

.placeholder {
  color: #c0c4cc;
}

.login-btn {
  height: 48px;
  background: #409eff;
  color: #fff;
  border-radius: 8px;
  font-size: 16px;
  font-weight: 500;
  border: none;
  margin-top: 10px;
  
  &::after {
    border: none;
  }
}

.tips {
  text-align: center;
  margin-top: 20px;
}

.tip-text {
  font-size: 12px;
  color: #909399;
}
</style>
```

### 操作步骤

1.  在项目目录 `blog-app/pages/mine/` 下新建文件 `login.vue`。
2.  将上述代码复制进去。
3.  重新运行项目，报错即可解决。