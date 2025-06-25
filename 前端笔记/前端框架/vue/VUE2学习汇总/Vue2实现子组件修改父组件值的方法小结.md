# Vue2实现子组件修改父组件值的方法小结

## 1. 使用 props 和 $emit

这是 Vue 官方推荐的方式。父组件通过 props 向子组件传递数据，子组件通过 $emit 触发事件来通知父组件修改数据。

实现步骤：

父组件：通过 props 向子组件传递数据，并监听子组件的事件。

子组件：通过 $emit 触发事件，并将新值传递给父组件。

示例代码：

```
<!-- 父组件 Parent.vue -->
<template>
  <div>
    <p>父组件的值: {{ parentValue }}</p>
    <Child :value="parentValue" @update-value="updateParentValue" />
  </div>
</template>

<script>
import Child from './Child.vue';

export default {
  components: {
    Child,
  },
  data() {
    return {
      parentValue: 'Hello',
    };
  },
  methods: {
    updateParentValue(newValue) {
      this.parentValue = newValue;
    },
  },
};
</script>

```

```
<template>
  <div>
    <p>子组件的值: {{ value }}</p>
    <button @click="updateValue">修改父组件的值</button>
  </div>
</template>

<script>
export default {
  props: {
    value: {
      type: String,
      required: true,
    },
  },
  methods: {
    updateValue() {
      const newValue = 'Updated Value';
      this.$emit('update-value', newValue); // 触发事件并传递新值
    },
  },
};
</script>

```



## 2. 使用 .sync 修饰符

Vue 2.3+ 提供了 .sync 修饰符，可以简化父子组件之间的双向绑定。

实现步骤：

父组件：使用 :propName.sync 语法向子组件传递数据。

子组件：通过 this.$emit(‘update:propName’, newValue) 更新父组件的数据。

示例代码：

```
<template>
  <div>
    <p>父组件的值: {{ parentValue }}</p>
    <Child :value.sync="parentValue" />
  </div>
</template>

<script>
import Child from './Child.vue';

export default {
  components: {
    Child,
  },
  data() {
    return {
      parentValue: 'Hello',
    };
  },
};
</script>

```

```
<template>
  <div>
    <p>子组件的值: {{ value }}</p>
    <button @click="updateValue">修改父组件的值</button>
  </div>
</template>

<script>
export default {
  props: {
    value: {
      type: String,
      required: true,
    },
  },
  methods: {
    updateValue() {
      const newValue = 'Updated Value';
      this.$emit('update:value', newValue); // 使用 .sync 语法更新父组件数据
    },
  },
};
</script>

```



## 3. 使用 v-model

如果子组件需要修改父组件的一个特定值（通常是表单控件），可以使用 v-model。

实现步骤：
父组件：使用 v-model 绑定数据。

子组件：通过 model 选项定义 prop 和事件，并在需要时触发事件。

示例代码：

```
<template>
  <div>
    <p>父组件的值: {{ parentValue }}</p>
    <Child v-model="parentValue" />
  </div>
</template>

<script>
import Child from './Child.vue';

export default {
  components: {
    Child,
  },
  data() {
    return {
      parentValue: 'Hello',
    };
  },
};
</script>

```

```
<template>
  <div>
    <p>子组件的值: {{ value }}</p>
    <button @click="updateValue">修改父组件的值</button>
  </div>
</template>

<script>
export default {
  model: {
    prop: 'value', // 定义 prop 名称
    event: 'update-value', // 定义事件名称
  },
  props: {
    value: {
      type: String,
      required: true,
    },
  },
  methods: {
    updateValue() {
      const newValue = 'Updated Value';
      this.$emit('update-value', newValue); // 触发事件更新父组件数据
    },
  },
};
</script>

```



## 4. 使用 Vuex（状态管理）

如果项目复杂，父子组件之间的数据传递较多，可以使用 Vuex 进行全局状态管理。

实现步骤：

安装 Vuex：

```
npm install vuex
```

定义 Vuex Store：

```
// store.js
import Vue from 'vue';
import Vuex from 'vuex';

Vue.use(Vuex);

export default new Vuex.Store({
  state: {
    sharedValue: 'Hello',
  },
  mutations: {
    updateValue(state, newValue) {
      state.sharedValue = newValue;
    },
  },
});

```

在父组件和子组件中使用 Vuex：

```
<template>
  <div>
    <p>父组件的值: {{ sharedValue }}</p>
    <Child />
  </div>
</template>

<script>
import { mapState } from 'vuex';
import Child from './Child.vue';

export default {
  components: {
    Child,
  },
  computed: {
    ...mapState(['sharedValue']),
  },
};
</script>

```

```
<template>
  <div>
    <p>子组件的值: {{ sharedValue }}</p>
    <button @click="updateValue">修改父组件的值</button>
  </div>
</template>

<script>
import { mapState, mapMutations } from 'vuex';

export default {
  computed: {
    ...mapState(['sharedValue']),
  },
  methods: {
    ...mapMutations(['updateValue']),
    updateValue() {
      this.updateValue('Updated Value'); // 调用 Vuex mutation 更新数据
    },
  },
};
</script>

```



## 总结

简单场景：使用 props 和 $emit 或 .sync 修饰符。

表单控件：使用 v-model。