# mac-dev-setup

mac-dev-setup 是一个面向 macOS 的一键开发环境初始化脚本，帮助你在新机器或者重装后的系统中快速配置常用的 CLI、编程语言与 Docker 服务。脚本目前覆盖 Apple Silicon 与 Intel 架构，并附带基于 docker-compose 的 MySQL/Redis 开发环境示例。

## 功能概览
- 安装并配置 Xcode Command Line Tools、Homebrew、Git、SSH 密钥
- 自动安装 Node.js (LTS)、Python 3.12、Java (OpenJDK 21)、Go、Docker CLI 等常用语言/工具
- 配置 npm、pip、Go Modules 等镜像/代理，加速国内开发环境
- 生成 SSH 密钥并自动测试 GitHub 连接，减少手动排查
- 提供 `docker-services/` 示例，使用 docker-compose 运行 MySQL 8 + Redis 7

## 快速开始
```bash
# 克隆仓库
Git clone git@github.com:JundyStar/mac-dev-setup.git
cd mac-dev-setup

# 赋予执行权限
chmod +x install-dev-env.sh

# 运行主脚本（全流程自动执行，可能需要输入一次管理员密码）
./install-dev-env.sh
```

> **提示**：如果只想单独安装 Homebrew，可运行 `install-homebrew.sh`。

## 脚本说明
| 文件 | 作用 |
| --- | --- |
| `install-dev-env.sh` | 主脚本。依次安装 CLI、语言环境、Docker、配置 SSH/镜像等，并附带检测逻辑。|
| `install-homebrew.sh` | Homebrew 单独安装脚本，适合网络受限或需要单独配置时使用。|
| `docker-services/` | Docker Compose 示例（MySQL + Redis）及使用说明。|

## docker-services
```
cd docker-services
# 启动服务（后台）
docker compose up -d
# 查看状态
docker compose ps
# 查看日志
docker compose logs -f
```
- MySQL 默认端口 `3306`，root 密码 `root123456`，默认数据库 `mydb`
- Redis 默认端口 `6379`，如需密码可在 compose 文件中启用
- 数据通过 Docker Volume 持久化，可在 README 中查看更多说明

## 注意事项
- 脚本需要网络访问 GitHub/Homebrew 镜像，请确保代理或网络通畅
- 某些步骤（Homebrew、Java）会请求管理员密码
- 运行完成后建议重新打开终端或执行 `source ~/.zprofile` 让环境变量生效
- SSH 测试输出 `does not provide shell access` 属于正常现象

## 贡献与反馈
欢迎提交 Issue 或 PR 改进脚本。可以：
1. Fork 本仓库
2. 创建新分支并提交改动
3. 发送 Pull Request

## 许可证
MIT License
