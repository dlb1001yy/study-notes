# vue 父组件获取子组件里面的data数据

在Vue中，父组件可以通过`ref`引用子组件，并通过`$refs`属性来访问子组件的数据。以下是实现步骤：

1. 在子组件中设置data：** 首先，在子组件中设置需要获取的数据，例如：

```vue
// 子组件中
export default {
  data() {
    return {
      childData: '子组件数据'
    }
  }
}
```

2. 在父组件引用子组件：** 在父组件中使用`ref`引用子组件，并通过`$refs`属性来访问子组件的数据。例如：

```vue
<!-- 父组件中 -->
<template>
  <div>
    <child-component ref="childComponent"></child-component>
    <button @click="getChildData">获取子组件数据</button>
  </div>
</template>
<script>
import ChildComponent from './ChildComponent.vue'
export default {
  components: {
    ChildComponent
  },
  methods: {
    getChildData() {
      const childData = this.$refs.childComponent.childData
      console.log(childData) // 输出子组件数据
    }
  }
}
</script>
```

通过以上步骤，父组件可以通过`$refs`属性访问子组件的数据。在父组件中使用`this.$refs.childComponent`来获取子组件实例，然后通过`.`操作符访问子组件中的数据或方法。这样就可以实现父组件获取子组件里面的data。

## 关于Vue中，父组件获取子组件的数据（子组件调用父组件函数）的方法

1. 父组件调用子组件时，在调用处传给子组件一个方法

```vue
:on-update="updateData"
```

2. 子组件在props中，接收这个方法并声明

```
props: {　onUpdate: Function }
```

3. 子组件中，需要通知父组件时，调用onUpdate这个方法，并传入参数data

```
this.opUpdate(data)
```

4. 父组件中，通过updataData方法，获取到子组件传过来的data，并做以操作

```vue
updateData (data) {　
	// 这里可以使用子组件传过来的数据data　
	// 也可以放子组件需要调用的父组件方法
}
```