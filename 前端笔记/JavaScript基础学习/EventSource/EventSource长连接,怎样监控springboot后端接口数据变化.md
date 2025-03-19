# EventSource长连接,怎样监控springboot后端接口数据变化

在使用JavaScript的`EventSource`接口（也称为`Server-Sent Events`，SSE）与Spring Boot后端进行长连接时，监控后端接口数据变化通常涉及到以下几个步骤：

### 1. 创建Spring Boot后端

首先，确保你的Spring Boot后端可以发送SSE事件。你可以使用`SseEmitter`来发送事件。例如，创建一个控制器来发送事件：

```java
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;
 
import java.io.IOException;
import java.util.concurrent.CopyOnWriteArrayList;
 
@RestController
public class SseController {
 
    private final CopyOnWriteArrayList<SseEmitter> emitters = new CopyOnWriteArrayList<>();
 
    @GetMapping("/stream")
    public SseEmitter stream() {
        SseEmitter emitter = new SseEmitter();
        emitters.add(emitter);
        emitter.onCompletion(() -> emitters.remove(emitter));
        emitter.onTimeout(() -> emitters.remove(emitter));
        return emitter;
    }
 
    public void send(String message) {
        emitters.forEach(emitter -> {
            try {
                emitter.send(SseEmitter.event().name("message").data(message));
            } catch (IOException e) {
                emitter.completeWithError(e);
            }
        });
    }
}
```

### 2. 前端使用`EventSource`连接后端

在前端，使用`EventSource`连接到Spring Boot后端：

```js
var source = new EventSource('/stream');
 
source.onmessage = function(event) {
    console.log('Message from server ', event.data);
};
 
source.onerror = function(error) {
    console.error('EventSource failed:', error);
    source.close();
};
```

### 3. 触发后端发送数据变化

在Spring Boot后端，当需要发送数据变化时，调用`send`方法：

```java
@Autowired
private SseController sseController;
 
public void notifyClients(String message) {
    sseController.send(message);
}
```

### 4. 监控连接状态和错误处理

确保处理连接中断和错误：

```js
source.addEventListener('open', function(event) {
    console.log('Connection opened');
});
 
source.addEventListener('error', function(event) {
    if (event.eventPhase === EventSource.CLOSED) {
        console.log('Connection closed');
    } else {
        console.error('Error occurred'); // 处理其他错误情况，如网络问题等。
    }
});
```

### 5. 安全性考虑（可选）

在生产环境中，考虑使用更安全的认证方式，例如通过HTTP头或JWT令牌来验证客户端。例如，在Spring Security中配置：

```java
@Configuration
public class WebSecurityConfig extends WebSecurityConfigurerAdapter {
    @Override
    protected void configure(HttpSecurity http) throws Exception {
        http.csrf().disable() // 根据实际情况禁用CSRF保护或使用其他方式保护。
            .authorizeRequests()
            .antMatchers("/stream").authenticated() // 确保只有认证用户可以访问SSE端点。
            .anyRequest().permitAll() // 其他请求允许所有人访问。
            .and()
            .httpBasic(); // 使用HTTP Basic认证。可以根据需要调整为其他认证方式。
    }
}
```

然后在前端发送请求时带上相应的认证信息。例如，通过Ajax请求携带Token：

~~~js
var source = new EventSource('/stream', { withCredentials: true }); // 如果服务器需要携带凭证（Cookies等）。 
``` 并在服务器端验证这些凭证。 确保前后端的安全性配置相匹配。
~~~

