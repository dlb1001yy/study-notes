## post：

```js
const res = await axios.post(url, 参数, { headers });例如：

export async function apireportheader(params, headers) {
  const res = await axios.post('/dmp/openApi/apireportheader', params, { headers });
  if (res.status === 200) {
    return res.data;
  }
  return Promise.reject(new Error(res.data.message));
}
语法：

let params = {  
    //请求参数设置
}
axios.post(url,params,{  headers:{    'token':localStorage.getItem("token")  }})
    .then(res=>{    
    console.log('res=>',res)           
})
```



## get：

```js
const res = await axios.get(`/xxx/${params.objectid}/xxx`, { headers: headers });

例如：
export async function multipleSynchronizations(params, headers) {
  const res = await axios.get(`/dmp-offlineComputation/offlineComputation/dataflow/${params.objectid}/execute`, { headers: headers });
  if (res.status === 200) {
    return res.data;
  }
  return Promise.reject(new Error(res.data.message));
}
语法：

let args = {  
    //请求参数设置
}
axios.get(url,{  headers:{    'token':localStorage.getItem("token")  },  params:args})
    .then(res=>{    console.log('res=>',res)           })
```



本文转自 <https://www.cnblogs.com/Ao-min/p/18561070>，如有侵权，请联系删除。