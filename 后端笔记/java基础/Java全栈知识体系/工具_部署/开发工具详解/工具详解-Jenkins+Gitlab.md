[#](#工具详解-jenkins-gitlab) 工具详解 - Jenkins+Gitlab
===============================================

> 我在尝试在容器中安装Jenkins时，初衷是希望使用docker in docker 的模式来实现Jenkins slave容器按需创建。在实现的时候需要在Jenkins 中安装Kubernetes插件。 kubernetes的插件目前来看存在一个Bug，这个bug很小但是会导致我们无法设置和kubernetes mastert认证的机制。Bug是由于配置代理时候是用的IP地址，但是jenkins必须加入http协议，可惜的是加入http协议后更新的代理又不能使用了，进入这种死循环了。所以这种方案暂时搁置。

So，这里我会写常用的实现自动化部署的方案之Jenkins+Gitlab这种模式，在小型的开发时候完全够用了，从来没有一致的最佳方案，只有适不适合咱们的团队方案。

* [工具详解 - Jenkins+Gitlab](#%E5%B7%A5%E5%85%B7%E8%AF%A6%E8%A7%A3---jenkinsgitlab)
  + [Jenkins的安装](#jenkins%E7%9A%84%E5%AE%89%E8%A3%85)
  + [Gitlab的安装](#gitlab%E7%9A%84%E5%AE%89%E8%A3%85)
  + [自动化部署配置](#%E8%87%AA%E5%8A%A8%E5%8C%96%E9%83%A8%E7%BD%B2%E9%85%8D%E7%BD%AE)
    - [创建普通编译Job](#%E5%88%9B%E5%BB%BA%E6%99%AE%E9%80%9A%E7%BC%96%E8%AF%91job)
      * [Jenkins创建一个Job，并配置git信息](#jenkins%E5%88%9B%E5%BB%BA%E4%B8%80%E4%B8%AAjob%E5%B9%B6%E9%85%8D%E7%BD%AEgit%E4%BF%A1%E6%81%AF)
      * [更改成公司artificatory配置](#%E6%9B%B4%E6%94%B9%E6%88%90%E5%85%AC%E5%8F%B8artificatory%E9%85%8D%E7%BD%AE)
    - [加入CI Trigger功能](#%E5%8A%A0%E5%85%A5ci-trigger%E5%8A%9F%E8%83%BD)
      * [Jenkins Trigger配置](#jenkins-trigger%E9%85%8D%E7%BD%AE)
      * [Gitlab配置webhook](#gitlab%E9%85%8D%E7%BD%AEwebhook)
      * [测试webhook:](#%E6%B5%8B%E8%AF%95webhook)
    - [加入CD功能](#%E5%8A%A0%E5%85%A5cd%E5%8A%9F%E8%83%BD)
      * [自动化运行脚本编写](#%E8%87%AA%E5%8A%A8%E5%8C%96%E8%BF%90%E8%A1%8C%E8%84%9A%E6%9C%AC%E7%BC%96%E5%86%99)
      * [Global配置SSH Server](#global%E9%85%8D%E7%BD%AEssh-server)
      * [Build Job中配置PostBuild，Over SSH](#build-job%E4%B8%AD%E9%85%8D%E7%BD%AEpostbuildover-ssh)
      * [更新并提交代码](#%E6%9B%B4%E6%96%B0%E5%B9%B6%E6%8F%90%E4%BA%A4%E4%BB%A3%E7%A0%81)
      * [触发编译和自动化部署](#%E8%A7%A6%E5%8F%91%E7%BC%96%E8%AF%91%E5%92%8C%E8%87%AA%E5%8A%A8%E5%8C%96%E9%83%A8%E7%BD%B2)
      * [Tigger Build Logs](#tigger-build-logs)
      * [查看网站更新](#%E6%9F%A5%E7%9C%8B%E7%BD%91%E7%AB%99%E6%9B%B4%E6%96%B0)
  + [参考文档](#%E5%8F%82%E8%80%83%E6%96%87%E6%A1%A3)

[#](#jenkins的安装) Jenkins的安装
---------------------------

RedHat Linux RPM packages for Jenkins - https://pkg.jenkins.io/redhat-stable/

To use this repository, run the following command:

```
sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io.key

```

If you've previously imported the key from Jenkins, the "rpm --import" will fail because you already have a key. Please ignore that and move on.

You will need to explicitly install a Java runtime environment, because Oracle's Java RPMs are incorrect and fail to register as providing a java dependency. Thus, adding an explicit dependency requirement on Java would force installation of the OpenJDK JVM.

2.54 (2017-04) and newer: Java 8 1.612 (2015-05) and newer: Java 7 With that set up, the Jenkins package can be installed with:

```
yum install jenkins

```

See Wiki for more information, including how Jenkins is run and where the configuration is stored, etc.

[#](#gitlab的安装) Gitlab的安装
-------------------------

自己网上找吧，但是安装8.0+的版本，因为后面webhooks是有版本的要求的。

[#](#自动化部署配置) 自动化部署配置
---------------------

### [#](#创建普通编译job) 创建普通编译Job

#### [#](#jenkins创建一个job-并配置git信息) Jenkins创建一个Job，并配置git信息

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_4.png)

> 注意，这里连接Gitlab需要配置认证

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_8.png)

> 同时，保证jenkins机器安装了Java， maven。

Maven 中需要配置成我们自己的仓库，配置settings.xm即可。

```
[root@jenkins ~]# find / -name settings.xml
/etc/maven/settings.xml
/var/lib/jenkins/.m2/settings.xml
/usr/share/maven/conf/settings.xml
[root@jenkins ~]# cat /usr/share/maven/conf/settings.xml

```

#### [#](#更改成公司artificatory配置) 更改成公司artificatory配置

```
   <mirror>
      <id>mirrorId_2</id>
      <mirrorOf>*</mirrorOf>
      <name>Human Readable Name for this Mirror.</name>
      <url>http://maven.aliyun.com/nexus/content/groups/public/</url>
    </mirror>-->
   <mirror>
      <id>mirrorId_1</id>
      <mirrorOf>*</mirrorOf>
      <name>Human Readable Name for this Mirror.</name>
      <url>http://139.24.120.251:58086/artifactory/list/maven2/</url>
    </mirror>

```

### [#](#加入ci-trigger功能) 加入CI Trigger功能

#### [#](#jenkins-trigger配置) Jenkins Trigger配置

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_3.png)

#### [#](#gitlab配置webhook) Gitlab配置webhook

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_1.png)

#### [#](#测试webhook) 测试webhook:

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_2.png)

### [#](#加入cd功能) 加入CD功能

#### [#](#自动化运行脚本编写) 自动化运行脚本编写

```
[root@jenkins ~]# cat run.sh
#!/bin/bash
echo 'Checking scic document system status...'
SCIC_APP_PID=$(ps -ef | grep scic_paas_doc | grep -v grep | awk '{ print $2 }')
if [ -z "$SCIC_APP_PID" ]
  then
      echo Starting scic document...
      nohup java -jar scic_paas_doc-0.0.1-RELEASE.jar > doc.log 2>&1 &
      echo Started successfully.
else
    echo killing old service -  $SCIC_APP_PID ...
    kill $SCIC_APP_PID
    echo Restarting scic document...
    nohup java -jar scic_paas_doc-0.0.1-RELEASE.jar > doc.log 2>&1 &
    echo Restarted successfully.
fi

```

#### [#](#global配置ssh-server) Global配置SSH Server

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_7.png)

#### [#](#build-job中配置postbuild-over-ssh) Build Job中配置PostBuild，Over SSH

通过SSH上传jar，并使用脚本运行

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_5.png)

#### [#](#更新并提交代码) 更新并提交代码

```
pdai@pdai MINGW64 /d/git/k8s/scic_paas_doc (master)
$ git add .
warning: LF will be replaced by CRLF in src/main/resources/static/_sidebar.md.
The file will have its original line endings in your working directory.

pdai@pdai MINGW64 /d/git/k8s/scic_paas_doc (master)
$ git commit
warning: LF will be replaced by CRLF in src/main/resources/static/_sidebar.md.
The file will have its original line endings in your working directory.
[master warning: LF will be replaced by CRLF in src/main/resources/static/_sidebar.md.
The file will have its original line endings in your working directory.
50c1cc4] test trigger
warning: LF will be replaced by CRLF in src/main/resources/static/_sidebar.md.
The file will have its original line endings in your working directory.
 1 file changed, 1 insertion(+), 1 deletion(-)

pdai@pdai MINGW64 /d/git/k8s/scic_paas_doc (master)
$ git push
Counting objects: 7, done.
Delta compression using up to 4 threads.
Compressing objects: 100% (6/6), done.
Writing objects: 100% (7/7), 499 bytes | 0 bytes/s, done.
Total 7 (delta 5), reused 0 (delta 0)
To git@10.192.29.91:k8s_test/scic_paas_doc.git
   63b8ff4..50c1cc4  master -> master

```

#### [#](#触发编译和自动化部署) 触发编译和自动化部署

![](/images/jenkins_gitlab/ci_action_jenkins_gitlab_6.png)

#### [#](#tigger-build-logs) Tigger Build Logs

```
Started by GitLab push by daipeng
Building in workspace /var/lib/jenkins/workspace/SCIC_DOC_TRIGGER_BUILD
 > git rev-parse --is-inside-work-tree # timeout=10
Fetching changes from the remote Git repository
 > git config remote.origin.url git@10.192.29.91:k8s_test/scic_paas_doc.git # timeout=10
Fetching upstream changes from git@10.192.29.91:k8s_test/scic_paas_doc.git
 > git --version # timeout=10
using GIT_SSH to set credentials jenkins master server key
 > git fetch --tags --progress git@10.192.29.91:k8s_test/scic_paas_doc.git +refs/heads/*:refs/remotes/origin/*
 > git rev-parse remotes/origin/master^{commit} # timeout=10
 > git branch -a -v --no-abbrev --contains 50c1cc4499394d70919a470db5961cec00e65457 # timeout=10
Checking out Revision 50c1cc4499394d70919a470db5961cec00e65457 (origin/master)
Commit message: "test trigger"
 > git config core.sparsecheckout # timeout=10
 > git checkout -f 50c1cc4499394d70919a470db5961cec00e65457
 > git rev-list 99d919b08d5a2010fe750d4d920a10024401bc92 # timeout=10
[SCIC_DOC_TRIGGER_BUILD] $ /bin/sh -xe /tmp/jenkins3779972667920467885.sh
+ mvn package
[INFO] Scanning for projects...
[INFO]                                                                         
[INFO] ------------------------------------------------------------------------
[INFO] Building pass_doc 0.0.1-RELEASE
[INFO] ------------------------------------------------------------------------
[INFO] 
[INFO] --- maven-resources-plugin:2.6:resources (default-resources) @ scic_paas_doc ---
[INFO] Using 'UTF-8' encoding to copy filtered resources.
[INFO] Copying 1 resource
[INFO] Copying 71 resources
[INFO] 
[INFO] --- maven-compiler-plugin:3.1:compile (default-compile) @ scic_paas_doc ---
[INFO] Nothing to compile - all classes are up to date
[INFO] 
[INFO] --- maven-resources-plugin:2.6:testResources (default-testResources) @ scic_paas_doc ---
[INFO] Using 'UTF-8' encoding to copy filtered resources.
[INFO] skip non existing resourceDirectory /var/lib/jenkins/workspace/SCIC_DOC_TRIGGER_BUILD/src/test/resources
[INFO] 
[INFO] --- maven-compiler-plugin:3.1:testCompile (default-testCompile) @ scic_paas_doc ---
[INFO] No sources to compile
[INFO] 
[INFO] --- maven-surefire-plugin:2.18.1:test (default-test) @ scic_paas_doc ---
[INFO] No tests to run.
[INFO] 
[INFO] --- maven-jar-plugin:2.6:jar (default-jar) @ scic_paas_doc ---
[INFO] Building jar: /var/lib/jenkins/workspace/SCIC_DOC_TRIGGER_BUILD/target/scic_paas_doc-0.0.1-RELEASE.jar
[INFO] 
[INFO] --- spring-boot-maven-plugin:1.4.1.RELEASE:repackage (default) @ scic_paas_doc ---
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time: 3.695s
[INFO] Finished at: Fri Jul 28 09:15:43 CST 2017
[INFO] Final Memory: 16M/237M
[INFO] ------------------------------------------------------------------------
SSH: Connecting from host [jenkins]
SSH: Connecting with configuration [PAAS_DOC_SERVER_200] ...
SSH: EXEC: STDOUT/STDERR from command [/root/run.sh] ...
Checking scic document system status...
killing old service - 19970 ...
Restarting scic document...
Restarted successfully.
SSH: EXEC: completed after 200 ms
SSH: Disconnecting configuration [PAAS_DOC_SERVER_200] ...
SSH: Transferred 1 file(s)
Finished: SUCCESS

```

#### [#](#查看网站更新) 查看网站更新

发现确实已经更新 啦。

[#](#参考文档) 参考文档
---------------

https://jenkins.io/doc/pipeline/tour/hello-world/

https://jenkins.io/user-handbook.pdf

http://www.cnblogs.com/kevingrace/p/5651447.html

http://www.cnblogs.com/ceshi2016/p/6529557.html

http://linuxsogood.org/1539.html

http://www.mamicode.com/info-detail-1264849.html

http://blog.didispace.com/spring-boot-run-backend/