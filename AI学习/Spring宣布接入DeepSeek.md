Spring正式宣布接入DeepSeek！说实话，这对我们开发者来说，简直就是一记“王炸”！想象一下，Spring一直是我们后端开发的主力工具，而DeepSeek这款AI模型，可是大有来头。

它不仅能够提供强大的AI服务，而且现在Spring已经帮我们把它轻松接入了，简直是开挂了！  

![图片](https://mmbiz.qpic.cn/sz_mmbiz_png/ytcTQO90QutFvyQaNqQaPibjqRNbL8Q6WK9C2icfkY5uIM2vtnSSuic0J3c94iboRpDLj89zNqbNoZjbNLHmcxCUhw/640?wx_fmt=png&from=appmsg&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

这下我们可以不再为接入各种AI模型而发愁了，尤其是在我们这些程序员日常面对不同的AI服务时，Spring的这一波操作，简直是“杀手锏”。

Spring AI，真的好像一个超级万能的适配器，帮我们解决了好多让人头疼的问题，比如模型调用、配置繁琐等。我们只需要轻轻松松地配置一下，就能把OpenAI、Hugging Face，甚至是国产的DeepSeek接入到我们的应用里。

### 一、Spring AI的三大亮点

1.  **统一接口**：  
    不管你要接入哪个AI服务商——OpenAI、Hugging Face还是DeepSeek，只要通过Spring AI，调用的方式就完全统一，简直是懒人必备！就像你随便打开一个APP，它的操作界面都是一样的，谁用谁知道。
    
2.  **简化配置**：  
    你还记得以前接入API时那复杂的配置吗？搞得我有时候都想辞职回家种地。现在有了Spring AI，你只需要配置一个文件，所有复杂的API密钥、模型参数等都自动搞定。你要做的，就是用点心去写业务代码，剩下的交给Spring！
    
3.  **灵活切换**：  
    如果哪天你突然想换个AI服务商（也许是因为DeepSeek太强了，或者突然被别的AI公司收购了），不用担心。你只需要改个配置文件，基本的业务代码一点不动，秒变切换，效率炸裂！
    

### 二、集成方式：两种玩法任你选

#### 方法一：伪装成OpenAI

这招简直是“偷天换日”，DeepSeek提供了OpenAI兼容模式，你可以像调用OpenAI一样来使用DeepSeek，简直无缝对接。Spring AI还专门为这个做了一个openai starter，只需要稍微改动URL和认证方式，就可以搞定了。

##### 步骤1：添加依赖

首先，我们需要在Maven项目中添加这个依赖：

`<dependency>       <groupId>org.springframework.ai</groupId>       <artifactId>spring-ai-openai-spring-boot-starter</artifactId>       <version>0.8.1</version>   </dependency>   `

##### 步骤2：修改配置文件

接着，在`application.yml`文件中配置DeepSeek的OpenAI兼容端点和API密钥。

`spring:     ai:       openai:         base-url: https://api.deepseek.com/v1  # DeepSeek的OpenAI式端点         api-key: sk-your-deepseek-key-here         chat.options:           model: deepseek-chat  # 使用DeepSeek的模型   `

**注意：**要记得去DeepSeek平台申请API密钥哦。

⚠️ **友情提醒：**目前 DeepSeek 官网暂停了 API 充值，但别慌，我们可以用一个稳定的中转站：腾讯云 API 代理：**https://curl.qcloud.com/T3M5yBHp**

##### 步骤3：在代码中调用

然后，你只需要在代码里写个简单的控制器，就能调用DeepSeek的模型生成响应了：

`@RestController   @RequestMapping("/ai")   public class ChatController {          private final ChatClient chatClient;          public ChatController(ChatClient.Builder chatClientBuilder) {           this.chatClient = chatClientBuilder.build();       }          @GetMapping("/chat")       public String generate(@RequestParam(value = "message") String message) {           return chatClient.prompt(message).call().content();       }   }   `

##### 步骤4：覆盖默认配置（可选）

如果你想用不同的模型或者参数，可以在调用时临时覆盖默认配置，灵活得不行！

`ChatResponse response = chatModel.call(       new Prompt(           "Generate the names of 5 famous pirates.",           OpenAiChatOptions.builder()               .withModel("deepseek-chat")               .withTemperature(0.4)               .build()       ));   `

#### 方法二：本地化部署

如果你不想依赖外部服务器，喜欢“独立自主”，那本地化部署就是你的菜。Spring AI还支持在本地或内网服务器中部署DeepSeek模型。通过Ollama工具，你可以将DeepSeek本地化部署。

##### 步骤1：部署DeepSeek本地模型

首先，你需要通过Ollama工具把DeepSeek部署到本地。这里已经有教程，大家可以参考一下【[**如何安装DeepSeek本地模型**](https://mp.weixin.qq.com/s?__biz=Mzk0MDI3MTE0MQ==&mid=2247505582&idx=1&sn=8d31ed8e43f89c3fae17a8849e680d7e&scene=21#wechat_redirect)】的教程，简直是搬砖神器。

##### 步骤2：添加依赖

然后，给你的Maven项目添加这个依赖：

`<dependency>       <groupId>org.springframework.ai</groupId>       <artifactId>spring-ai-ollama-spring-boot-starter</artifactId>       <version>0.8.1</version>   </dependency>   `

##### 步骤3：修改配置文件

接下来，在`application.yml`文件中配置Ollama的本地服务地址和DeepSeek模型名称。

`spring:     ai:       ollama:         base-url: http://localhost:11434         chat:           model: deepseek-r1:1.5b  # 本地模型名称   `

##### 步骤4：在代码中调用

最后，写个控制器，用来调用本地部署的DeepSeek模型，确保它能正确响应。

`@RestController   @RequestMapping("/ai")   public class ChatController {          private final ChatClient chatClient;          public ChatController(ChatClient.Builder chatClient) {           this.chatClient = chatClient.build();       }          @GetMapping("/chat")       public ResponseEntity<Flux<String>> chat(@RequestParam(value = "message") String message) {           try {               Flux<String> response = chatClient.prompt(message).stream().content();               return ResponseEntity.ok(response);           } catch (Exception e) {               return ResponseEntity.badRequest().build();           }       }   }   `

### 三、总结

这下你可以看到，Spring AI真的给我们带来了很大的便利！无论你是选择用DeepSeek的OpenAI兼容模式，还是直接在本地部署，这些操作都变得异常简单，而且Spring的设计真的是“人性化”到极致。

真心觉得，我们以后用AI服务的时候，配置这块的烦恼大大减少。

![图片](https://mmbiz.qpic.cn/sz_mmbiz_png/ytcTQO90QutFvyQaNqQaPibjqRNbL8Q6WE8Aib3T7GfqFl0ZDl8C5vd0YiblNK9EoBAlBn5DyJWwLqLCHP6zlic4Nw/640?wx_fmt=png&from=appmsg&tp=webp&wxfrom=5&wx_lazy=1&wx_co=1)

  

总之，无论是用Spring AI来接入DeepSeek，还是其他AI服务商，都变得如此轻松和高效。对于我们这些每天要忙代码的程序员来说，真是省了不少心！

最后，我为大家打造了一份deepseek的入门到精通教程，完全免费：**https://www.songshuhezi.com/deepseek**

**同时，也欢迎加入下方的交流群，一起研究deepseek的最新玩法**

![图片](https://mmbiz.qpic.cn/sz_mmbiz_png/ytcTQO90Quu4nPd5gVmkeu6TInPnsibS6zWUz2ibhTEHicvp67lJg53GQqlB7KtdCewDiaD4ACNibgV3hnZKqlnLMbg/640?wx_fmt=png&from=appmsg&wxfrom=5&wx_lazy=1&wx_co=1&tp=webp)

本文转自 <https://mp.weixin.qq.com/s?__biz=Mzk0MDI3MTE0MQ==&mid=2247505935&idx=1&sn=1bf6a5f00ce90b5b84d66294ccbf2b35&chksm=c3bd0d9279f9f2198e654f5f8f5e2abe2de4ed73fe8b1e891df8b0c0622d16b9a2c31ea29b2c&scene=27>，如有侵权，请联系删除。