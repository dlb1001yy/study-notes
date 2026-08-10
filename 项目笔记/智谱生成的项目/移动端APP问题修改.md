这个错误是因为在 `<script setup>` 语法中，`onReachBottom` 和 `onPullDownRefresh` 并没有像 Vue 的生命周期（如 `onMounted`）那样自动暴露，也不是全局变量，直接赋值会导致 `ReferenceError`。

在 UniApp 的 Vue 3 模式下，要使用这两个页面级生命周期，最稳妥且兼容性最好的方式是使用 **Options API**（Vue 2/3 通用写法），或者使用混合写法。

请将 `pages/index/index.vue` 的代码修改为以下 **Options API** 版本，即可彻底解决报错：

#### `pages/index/index.vue` (修复版)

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

<script>
import { ref } from 'vue'
import api from '@/common/api.js'
import ArticleItem from '@/components/ArticleItem.vue'

export default {
  components: {
    ArticleItem
  },
  data() {
    return {
      tabs: [
        { label: '全部', value: 'all' },
        { label: '原创', value: 'original' },
        { label: '转载', value: 'reproduced' },
        { label: '翻译', value: 'translated' }
      ],
      typeMap: { all: null, original: 0, reproduced: 1, translated: 2 },
      activeTab: 'all',
      list: [],
      page: 1,
      loading: false,
      hasMore: true
    }
  },
  onLoad() {
    this.fetchData()
  },
  // 页面触底事件
  onReachBottom() {
    if (!this.loading && this.hasMore) {
      this.page++
      this.fetchData()
    }
  },
  // 下拉刷新事件
  onPullDownRefresh() {
    this.page = 1
    this.hasMore = true
    this.list = [] // 清空列表
    this.fetchData().then(() => {
      uni.stopPullDownRefresh()
    })
  },
  methods: {
    async fetchData() {
      if (this.loading || !this.hasMore) return
      this.loading = true
      
      try {
        const res = await api.getArticles({
          current: this.page,
          size: 10,
          type: this.typeMap[this.activeTab]
        })
        
        if (this.page === 1) {
          this.list = res.data.records
        } else {
          this.list = [...this.list, ...res.data.records]
        }
        this.hasMore = res.data.records.length === 10
      } catch (e) {
        console.error(e)
      } finally {
        this.loading = false
      }
    },
    
    switchTab(val) {
      if (this.activeTab === val) return
      this.activeTab = val
      this.page = 1
      this.hasMore = true
      this.fetchData()
    },
    
    goDetail(id) {
      uni.navigateTo({ url: `/pages/article/detail?id=${id}` })
    }
  }
}
</script>

<style lang="scss" scoped>
.container {
  min-height: 100vh;
  background: #f5f7fa;
}

.banner {
  padding: 30px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  color: #fff;
  text-align: center;
}

.title {
  font-size: 20px;
  font-weight: bold;
}

.tabs {
  display: flex;
  background: #fff;
  padding: 10px;
  border-bottom: 1px solid #eee;
  position: sticky;
  top: 0;
  z-index: 10;
}

.tab {
  flex: 1;
  text-align: center;
  font-size: 14px;
  color: #666;
  position: relative;
  padding: 5px 0;
}

.tab.active {
  color: #409eff;
  font-weight: bold;
}

.tab.active::after {
  content: '';
  position: absolute;
  bottom: -8px;
  left: 50%;
  transform: translateX(-50%);
  width: 20px;
  height: 3px;
  background: #409eff;
  border-radius: 2px;
}

.list {
  padding: 10px;
}

.status {
  text-align: center;
  padding: 15px;
  color: #999;
  font-size: 12px;
}
</style>
```

### 修改说明：
1.  **移除了 `<script setup>`**：改回标准的 Vue 3 Options API 写法（`export default { ... }`）。
2.  **修正生命周期**：将 `onReachBottom` 和 `onPullDownRefresh` 定义在 `export default` 的根层级，这样 UniApp 运行时才能正确找到并调用这些函数，解决了 `ReferenceError` 报错。
3.  **数据结构**：将 `ref` 定义的数据移至 `data()` 函数中，将方法移至 `methods` 对象中。