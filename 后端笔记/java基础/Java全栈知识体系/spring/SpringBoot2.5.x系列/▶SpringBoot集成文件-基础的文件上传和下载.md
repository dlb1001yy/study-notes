[#](#▶springboot集成文件-基础的文件上传和下载) ▶SpringBoot集成文件 - 基础的文件上传和下载
=============================================================

> 项目中常见的功能是需要将数据文件（比如Excel,csv)上传到服务器端进行处理，亦或是将服务器端的数据以某种文件形式（比如excel,pdf,csv,word)下载到客户端。本文主要介绍基于SpringBoot的对常规文件的上传和下载，以及常见的问题等。@pdai

* [▶SpringBoot集成文件 - 基础的文件上传和下载](#springboot%E9%9B%86%E6%88%90%E6%96%87%E4%BB%B6---%E5%9F%BA%E7%A1%80%E7%9A%84%E6%96%87%E4%BB%B6%E4%B8%8A%E4%BC%A0%E5%92%8C%E4%B8%8B%E8%BD%BD)
  + [知识准备](#%E7%9F%A5%E8%AF%86%E5%87%86%E5%A4%87)
    - [哪些场景需要文件上传和下载](#%E5%93%AA%E4%BA%9B%E5%9C%BA%E6%99%AF%E9%9C%80%E8%A6%81%E6%96%87%E4%BB%B6%E4%B8%8A%E4%BC%A0%E5%92%8C%E4%B8%8B%E8%BD%BD)
  + [实现案例](#%E5%AE%9E%E7%8E%B0%E6%A1%88%E4%BE%8B)
    - [Pom依赖](#pom%E4%BE%9D%E8%B5%96)
    - [文件上传](#%E6%96%87%E4%BB%B6%E4%B8%8A%E4%BC%A0)
    - [文件下载](#%E6%96%87%E4%BB%B6%E4%B8%8B%E8%BD%BD)
  + [进一步理解](#%E8%BF%9B%E4%B8%80%E6%AD%A5%E7%90%86%E8%A7%A3)
    - [SpringBoot文件上传大小参数？](#springboot%E6%96%87%E4%BB%B6%E4%B8%8A%E4%BC%A0%E5%A4%A7%E5%B0%8F%E5%8F%82%E6%95%B0)
    - [多个文件上传？](#%E5%A4%9A%E4%B8%AA%E6%96%87%E4%BB%B6%E4%B8%8A%E4%BC%A0)
  + [示例源码](#%E7%A4%BA%E4%BE%8B%E6%BA%90%E7%A0%81)
  + [参考文章](#%E5%8F%82%E8%80%83%E6%96%87%E7%AB%A0)

[#](#知识准备) 知识准备
---------------

> 需要理解文件上传和下载的常见场景和技术手段。@pdai

### [#](#哪些场景需要文件上传和下载) 哪些场景需要文件上传和下载

项目中常见的功能是需要将数据文件（比如Excel,csv)上传到服务器端进行处理，亦或是将服务器端的数据以某种文件形式（比如excel,pdf,csv,word)下载到客户端。

[#](#实现案例) 实现案例
---------------

> 本例子主要展示文件的上传和文件的下载。

### [#](#pom依赖) Pom依赖

引入spring-boot-starter-web即可

```
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>

```

### [#](#文件上传) 文件上传

上传一个文件，并保存到本地文件夹中

```
@PostMapping("/upload")
public ResponseResult<String> upload(@RequestParam(value = "file", required = true) MultipartFile file) {
    try {
        // 本地文件保存位置
        String uploadPath = "/Users/pdai/uploadFile"; // 改这里
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdir();
        }
        log.info(uploadDir.getAbsolutePath());

        // 本地文件
        File localFile = new File(uploadPath + File.separator + file.getOriginalFilename());

        // transfer to local
        file.transferTo(localFile);
    } catch (Exception e) {
        e.printStackTrace();
        return ResponseResult.fail(e.getMessage());
    }
    return ResponseResult.success();
}

```

通过postman，模拟上传的请求

![](/images/spring/springboot/springboot-file-updownload-2.png)

上传文件结果：

![](/images/spring/springboot/springboot-file-updownload-1.png)

### [#](#文件下载) 文件下载

从本地文件夹中读取文件，并通过http下载

```
@GetMapping("/download")
public void download(HttpServletResponse response) {
    response.reset();
    response.setContentType("application/octet-stream");
    response.setHeader("Content-disposition",
            "attachment;filename=file_" + System.currentTimeMillis() + ".hprof");

    // 从文件读到servlet response输出流中
    File file = new File("/Users/pdai/pdai_heap_dump_test.hprof"); // 改这里
    try (FileInputStream inputStream = new FileInputStream(file);) { // try-with-resources
        byte[] b = new byte[1024];
        int len;
        while ((len = inputStream.read(b)) > 0) {
            response.getOutputStream().write(b, 0, len);
        }
    } catch (IOException e) {
        e.printStackTrace();
    }
}

```

下载文件

![](/images/spring/springboot/springboot-file-updownload-3.png)

注：

如果使用postman下载文件，默认的response大小是50MB，下载大于50MB的文件需要在这里自行设置。

![](/images/spring/springboot/springboot-file-updownload-4.png)

[#](#进一步理解) 进一步理解
-----------------

> 通过如下几个问题进一步理解。

### [#](#springboot文件上传大小参数) SpringBoot文件上传大小参数？

SpringBoot对上传的文件大小有限制，默认的最大每个文件配置最大为1MB，默认多个文件上传（上传目标文件夹）总大小是10MB。

```
spring:
  servlet:
    multipart:
      max-file-size: 1024MB # 单个文件大小
      max-request-size: 10240MB # 总文件大小（允许存储文件的文件夹大小）

```

更多其它的参数可以参看MultipartProperties类

```
@ConfigurationProperties(prefix = "spring.servlet.multipart", ignoreUnknownFields = false)
public class MultipartProperties {

	/**
	 * Whether to enable support of multipart uploads.
	 */
	private boolean enabled = true;

	/**
	 * Intermediate location of uploaded files.
	 */
	private String location;

	/**
	 * Max file size.
	 */
	private DataSize maxFileSize = DataSize.ofMegabytes(1);

	/**
	 * Max request size.
	 */
	private DataSize maxRequestSize = DataSize.ofMegabytes(10);

	/**
	 * Threshold after which files are written to disk.
	 */
	private DataSize fileSizeThreshold = DataSize.ofBytes(0);

	/**
	 * Whether to resolve the multipart request lazily at the time of file or parameter
	 * access.
	 */
	private boolean resolveLazily = false;

}

```

### [#](#多个文件上传) 多个文件上传？

Spring支持接收多个文件的，只需要用MultipartFile接收即可

```
@PostMapping("/upload")
public ResponseResult<String> upload(MultipartFile[] files) {

}

```

[#](#示例源码) 示例源码
---------------

https://github.com/realpdai/tech-pdai-spring-demos

[#](#参考文章) 参考文章
---------------

https://www.jianshu.com/p/95469ecfbb62