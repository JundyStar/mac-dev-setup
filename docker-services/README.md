# Docker Compose - MySQL & Redis 服务

这个目录包含了使用 Docker Compose 部署 MySQL 和 Redis 的配置文件。

## 服务说明

### MySQL 8.0
- **端口**: 3306
- **Root 密码**: `root123456`（建议修改）
- **默认数据库**: `mydb`
- **默认用户**: `appuser` / `app123456`（可选）
- **数据持久化**: `mysql_data` 卷

### Redis 7.2
- **端口**: 6379
- **密码**: 无（如需密码，修改 docker-compose.yml）
- **数据持久化**: `redis_data` 卷

## 使用方法

### 1. 启动服务

```bash
# 进入目录
cd docker-services

# 启动所有服务（后台运行）
docker compose up -d

# 或者前台运行（查看日志）
docker compose up
```

### 2. 查看服务状态

```bash
# 查看运行中的容器
docker compose ps

# 查看日志
docker compose logs

# 查看特定服务的日志
docker compose logs mysql
docker compose logs redis
```

### 3. 停止服务

```bash
# 停止服务（保留数据）
docker compose stop

# 停止并删除容器（数据卷保留）
docker compose down

# 停止并删除容器和数据卷（⚠️ 会删除所有数据）
docker compose down -v
```

### 4. 连接服务

#### 连接 MySQL

```bash
# 使用命令行连接
docker exec -it mysql-server mysql -uroot -proot123456

# 或者使用本地 MySQL 客户端
mysql -h127.0.0.1 -P3306 -uroot -proot123456
```

#### 连接 Redis

```bash
# 使用命令行连接
docker exec -it redis-server redis-cli

# 或者使用本地 Redis 客户端
redis-cli -h 127.0.0.1 -p 6379
```

### 5. 修改配置

#### 修改 MySQL Root 密码

编辑 `docker-compose.yml`，修改 `MYSQL_ROOT_PASSWORD` 的值。

#### 启用 Redis 密码

编辑 `docker-compose.yml`，取消注释 Redis 的 `--requirepass` 命令：

```yaml
command: 
  redis-server --requirepass redis123456
```

#### 修改端口映射

如果 3306 或 6379 端口已被占用，可以修改 `docker-compose.yml` 中的端口映射：

```yaml
ports:
  - "3307:3306"  # 将 MySQL 映射到 3307 端口
  - "6380:6379"  # 将 Redis 映射到 6380 端口
```

## 数据持久化

所有数据都保存在 Docker 卷中：

```bash
# 查看数据卷
docker volume ls

# 查看数据卷详情
docker volume inspect mysql_data
docker volume inspect redis_data

# 备份 MySQL 数据
docker exec mysql-server mysqldump -uroot -proot123456 --all-databases > backup.sql

# 恢复 MySQL 数据
docker exec -i mysql-server mysql -uroot -proot123456 < backup.sql
```

## 健康检查

两个服务都配置了健康检查，可以通过以下命令查看：

```bash
docker compose ps
```

如果服务健康，STATUS 列会显示 `healthy`。

## 注意事项

1. **密码安全**: 默认密码仅为开发环境使用，生产环境请务必修改
2. **端口冲突**: 确保 3306 和 6379 端口未被占用
3. **数据备份**: 定期备份重要数据
4. **资源限制**: 可以根据需要添加资源限制配置

## 常用命令总结

```bash
# 启动
docker compose up -d

# 停止
docker compose stop

# 重启
docker compose restart

# 查看日志
docker compose logs -f

# 查看状态
docker compose ps

# 进入容器
docker exec -it mysql-server bash
docker exec -it redis-server sh

# 删除所有（包括数据卷）
docker compose down -v
```

