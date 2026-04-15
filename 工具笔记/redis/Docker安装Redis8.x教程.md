下面给你一份 **最简洁、可直接执行** 的 **Docker 安装 Redis 8.x** 教程（含持久化、密码、配置文件、集群模式可选）。

------

# ✅ 1. 拉取 Redis 8.x 镜像

Redis 8 已经在官方 docker hub 上：

```bash
docker pull redis:8
```

若需最新 nightly：

```bash
docker pull redis:8-alpine
```

------

# ✅ 2. 最简单运行（默认配置）

```bash
docker run -d --name redis8 -p 6379:6379 redis:8
```

------

# ✅ 3. 开启持久化（本地目录挂载）

```bash
mkdir -p /opt/redis8/data

docker run -d --name redis8 \
  -p 6379:6379 \
  -v /opt/redis8/data:/data \
  redis:8 \
  redis-server --appendonly yes
```

------

# ✅ 4. 设置访问密码

Redis 8 可以直接通过 `--requirepass` 设置：

```bash
docker run -d --name redis8 \
  -p 6379:6379 \
  -v /opt/redis8/data:/data \
  redis:8 \
  redis-server --appendonly yes --requirepass "MyStrongPass123"
```

------

# ✅ 5. 使用自定义 redis.conf

如果你想指定 redis.conf：

1. 创建配置文件路径：

```bash
mkdir -p /opt/redis8/conf
nano /opt/redis8/conf/redis.conf
```

例如内容：

```
bind 0.0.0.0
appendonly yes
requirepass MyStrongPass123
```

1. 启动

```bash
docker run -d --name redis8 \
  -p 6379:6379 \
  -v /opt/redis8/conf/redis.conf:/etc/redis/redis.conf \
  -v /opt/redis8/data:/data \
  redis:8 \
  redis-server /etc/redis/redis.conf
```

------

# ✅ 6. 使用 Docker Compose（推荐）

创建 `docker-compose.yml`：

```yaml
version: "3"
services:
  redis:
    image: redis:8
    container_name: redis8
    restart: always
    ports:
      - "6379:6379"
    volumes:
      - ./data:/data
      - ./redis.conf:/etc/redis/redis.conf
    command: ["redis-server", "/etc/redis/redis.conf"]
```

启动：

```bash
docker compose up -d
```

------

# 🧩 7. Redis 8.x 集群（可选）

单机三节点示例：

```bash
docker network create redis8-net

for port in 7001 7002 7003; do
  mkdir -p /opt/redis-cluster/$port
  docker run -d --name redis-$port --net redis8-net \
    -p $port:$port \
    -v /opt/redis-cluster/$port:/data \
    redis:8 \
    redis-server --port $port --cluster-enabled yes --cluster-config-file nodes.conf --cluster-node-timeout 5000
done
```

创建集群：

```bash
docker exec -it redis-7001 redis-cli \
  --cluster create redis-7001:7001 redis-7002:7002 redis-7003:7003 \
  --cluster-replicas 0
```

